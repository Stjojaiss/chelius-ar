import SwiftUI
import CoreLocation

/// GPS-guided walking screen with directional arrow and hot/cold proximity haptics.
struct WalkingView: View {

    enum Destination {
        case chelius
        case tool(ToolKind)
        case stone
    }

    let destination: Destination
    var onArrived: (() -> Void)?

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var location = LocationService()

    private let arRadius: CLLocationDistance = 10

    /// When true, GPS is replaced with a simulated ~4 m distance so the
    /// arrival haptics and AR button fire without walking to the real location.
    @State private var devSimulateNearby = false

    private var distanceToTarget: CLLocationDistance? {
        if devSimulateNearby { return 4.0 }
        guard let target = targetMarker,
              let userLoc = location.location else { return nil }
        return userLoc.distance(from: CLLocation(
            latitude:  target.latitude,
            longitude: target.longitude
        ))
    }

    private var targetMarker: Marker? {
        switch destination {
        case .chelius:          return coordinator.markers.first { $0.id == "chelius-start" }
        case .tool(let kind):   return coordinator.markers.first { $0.toolID == kind.rawValue }
        case .stone:            return coordinator.markers.first { $0.id == "stone-melaquarzdiorit" }
        }
    }

    /// Compass bearing from user to target (0-360 deg, true north).
    private var bearingToTarget: Double? {
        guard let userLoc = location.location, let target = targetMarker else { return nil }
        let lat1 = userLoc.coordinate.latitude  * .pi / 180
        let lat2 = target.latitude               * .pi / 180
        let dLon = (target.longitude - userLoc.coordinate.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let b = atan2(y, x) * 180 / .pi
        return (b + 360).truncatingRemainder(dividingBy: 360)
    }

    /// Arrow rotation relative to device heading.
    private var arrowDegrees: Double {
        guard let bearing = bearingToTarget, let hdg = location.heading else { return 0 }
        return bearing - hdg
    }

    // Stable timer publishers (created once per view instance — inline
    // publishers in onReceive reset on every body re-evaluation).
    private let secondTimer  = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let chevronTimer = Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()

    @State private var showARButton    = false
    @State private var hapticTick      = 0
    @State private var factIndex       = 0
    @State private var secondsOnScreen = 0
    @State private var chevronPhase    = 0

    // Side discoveries on the way to the stone: collectible stones offered
    // at fixed moments of the walk (each at most once per visit).
    @State private var pendingFind: Artifact?
    @State private var offeredFindIDs: Set<String> = []
    @State private var findBurst = 0

    private let sideFindSchedule: [(seconds: Int, id: String, discovery: String)] = [
        (18, "buntsandstein",
         "You pass a weathered outcrop of red sandstone — a loose piece lies at your feet."),
        (45, "granite-quartz",
         "Something glitters beside the path: a granite chunk with quartz crystals grown into it."),
        (75, "fern-fossil",
         "A flat shale plate leans against a root — with the imprint of an ancient fern."),
    ]

    private let odenwaldFacts = [
        "The rocks of the Odenwald are over 350 million years old.",
        "The Felsenmeer near Lautertal formed through frost weathering during the last ice age.",
        "Karl Chelius recorded the Felsenmeer on his geological map in 1888.",
        "Felsenmeer means \u{201C}sea of rocks\u{201D} — a field of weathered granite boulders.",
        "Melaquartz diorite is rich in quartz, feldspar, and dark minerals.",
        "The Bergstrasse-Odenwald Geopark has been a UNESCO Global Geopark since 2015."
    ]

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()

            // Dev skip (top-right) + Notebook button (top-left)
            VStack {
                HStack {
                    BrassIconButton(systemImage: "book.closed.fill",
                                    tint: BrandTokens.Color.brass,
                                    label: "Field notebook") {
                        coordinator.advance(to: .notebook)
                    }
                    .padding(.horizontal, BrandTokens.Space.s4)
                    .padding(.top, BrandTokens.Space.s9)

                    Spacer()

                    Button("Skip →") {
                        devSimulateNearby = true
                        withAnimation(BrandTokens.Motion.standard) { showARButton = true }
                        HapticEngine.notification(.success)
                    }
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.4))
                    .padding(.horizontal, BrandTokens.Space.s4)
                    .padding(.top, BrandTokens.Space.s9)
                }
                Spacer()
            }

            VStack(spacing: BrandTokens.Space.s6) {
                Spacer()

                directionalArrow

                VStack(spacing: BrandTokens.Space.s2) {
                    Text(destinationTitle)
                        .font(.system(.title2, design: .serif))
                        .foregroundStyle(BrandTokens.Color.parchment)

                    Text(proximityLabel)
                        .font(BrandTokens.Typeface.caption.weight(.semibold))
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundStyle(proximityColor.opacity(0.9))
                        .animation(.easeInOut(duration: 0.5), value: proximityLabel)
                }

                if let dist = distanceToTarget {
                    Text(formattedDistance(dist))
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.graniteMist)

                    if dist > farAwayThreshold {
                        ParchmentCard {
                            VStack(alignment: .leading, spacing: BrandTokens.Space.s2) {
                                HStack(spacing: BrandTokens.Space.s2) {
                                    Image(systemName: "mappin.and.ellipse")
                                        .font(.system(size: 13))
                                        .foregroundStyle(BrandTokens.Color.brass)
                                    Text("Not there yet")
                                        .font(BrandTokens.Typeface.caption.weight(.semibold))
                                        .tracking(1.5)
                                        .textCase(.uppercase)
                                        .foregroundStyle(BrandTokens.Color.brass)
                                }
                                Text("This experience takes place at the Felsenmeer near Lautertal. Come back once you're there — or tap \u{201C}Skip\u{201D} above to try it out here.")
                                    .font(.system(.callout, design: .serif))
                                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.horizontal, BrandTokens.Space.s5)
                        .transition(.opacity)
                    }
                } else {
                    Text("Locating you …")
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.graniteMist)
                }

                if case .stone = destination {
                    ParchmentCard {
                        VStack(alignment: .leading, spacing: BrandTokens.Space.s2) {
                            HStack(spacing: BrandTokens.Space.s2) {
                                Image(systemName: "book.closed.fill")
                                    .font(.system(size: 13))
                                    .foregroundStyle(BrandTokens.Color.brass)
                                Text("Did you know?")
                                    .font(BrandTokens.Typeface.caption.weight(.semibold))
                                    .tracking(1.5)
                                    .textCase(.uppercase)
                                    .foregroundStyle(BrandTokens.Color.brass)

                                Spacer()

                                // Opt-in narration: Chelius only speaks when asked.
                                BrassIconButton(systemImage: "speaker.wave.2.fill",
                                                size: .compact,
                                                tint: BrandTokens.Color.brass,
                                                label: "Read this fact aloud") {
                                    // Explicit tap on the speaker: the player
                                    // wants *this* fact now, so it takes over
                                    // from whatever is still running.
                                    SoundEngine.shared.playVoice("voice-walk-\(factIndex + 1)",
                                                                 volume: 0.9,
                                                                 interrupting: true)
                                }
                            }
                            Text(odenwaldFacts[factIndex])
                                .font(.system(.callout, design: .serif).italic())
                                .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .transition(.opacity)
                    .id(factIndex)
                    .animation(BrandTokens.Motion.standard, value: factIndex)
                }

                Spacer()

                if showARButton {
                    BrassButton(title: arrivalButtonTitle) {
                        onArrived?()
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s7)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }


            }
        }
        .animation(BrandTokens.Motion.standard, value: showARButton)
        .overlay {
            if let find = pendingFind {
                sideFindCard(find)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .overlay(ParticleBurstView(preset: .sparkle, trigger: findBurst,
                                   origin: .init(x: 0.5, y: 0.6)))
        .animation(BrandTokens.Motion.standard, value: pendingFind?.id)
        .preferredColorScheme(.dark)
        .onAppear {
            location.requestAuthorization()
            location.start()
        }
        .onDisappear {
            location.stop()
            SoundEngine.shared.stopVoices()
        }
        .onReceive(secondTimer) { _ in
            hapticTick += 1
            secondsOnScreen += 1
            fireProximityHaptic()
            offerSideFindIfDue()
            // Fact rotation lives on the stable 1 s timer: an inline
            // Timer.publish in onReceive gets recreated on every body
            // re-evaluation (the 1 s tick), so it never actually fired.
            // Facts rotate silently — narration is opt-in via the speaker
            // button so the walk never talks over the player.
            if case .stone = destination,
               secondsOnScreen % 15 == 0, secondsOnScreen > 0 {
                factIndex = (factIndex + 1) % odenwaldFacts.count
            }
        }
        .onReceive(chevronTimer) { _ in
            chevronPhase = (chevronPhase + 1) % 3
        }
        .onChange(of: distanceToTarget) { _, dist in
            guard let dist else { return }
            if dist < arRadius && !showARButton {
                withAnimation(BrandTokens.Motion.standard) { showARButton = true }
                HapticEngine.notification(.success)
            }
        }
    }

    // MARK: - Side Finds

    /// Offers the next scheduled side find (stone-walk only), skipping
    /// anything already collected or already offered this visit.
    private func offerSideFindIfDue() {
        guard case .stone = destination, pendingFind == nil else { return }
        for entry in sideFindSchedule where secondsOnScreen >= entry.seconds {
            guard !offeredFindIDs.contains(entry.id),
                  !ProgressStore.shared.progress.collectedArtifactIDs.contains(entry.id),
                  let artifact = BelongingsCatalog.artifact(entry.id) else { continue }
            offeredFindIDs.insert(entry.id)
            SoundEngine.shared.play("tool-found", volume: 0.8)
            HapticEngine.impact(.medium)
            withAnimation(BrandTokens.Motion.standard) { pendingFind = artifact }
            return
        }
    }

    private func discoveryText(for artifact: Artifact) -> String {
        sideFindSchedule.first { $0.id == artifact.id }?.discovery ?? artifact.shortDescription
    }

    private func sideFindCard(_ artifact: Artifact) -> some View {
        VStack {
            Spacer()
            VStack(spacing: BrandTokens.Space.s3) {
                HStack(spacing: BrandTokens.Space.s2) {
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.system(size: 14))
                        .foregroundStyle(BrandTokens.Color.brass)
                    Text("A find by the path")
                        .font(BrandTokens.Typeface.caption.weight(.semibold))
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundStyle(BrandTokens.Color.brass)
                }

                StoneSceneView(artifactKind: artifact.kind)
                    .frame(height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .allowsHitTesting(false)

                Text(discoveryText(for: artifact))
                    .font(.system(.callout, design: .serif).italic())
                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                BrassButton(title: "Collect \(artifact.name)", systemImage: "hand.point.down.fill") {
                    ProgressStore.shared.collectArtifact(artifact.id)
                    findBurst += 1
                    withAnimation(BrandTokens.Motion.standard) { pendingFind = nil }
                }

                BrassButton(title: "Leave it", systemImage: "xmark", prominence: .secondary) {
                    withAnimation(BrandTokens.Motion.standard) { pendingFind = nil }
                }
            }
            .padding(BrandTokens.Space.s5)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(BrandTokens.Color.parchment)
                    .shadow(color: .black.opacity(0.35), radius: 18, y: -4)
            )
            .padding(.horizontal, BrandTokens.Space.s4)
            .padding(.bottom, BrandTokens.Space.s5)
        }
    }

    // MARK: - Directional Arrow

    private var directionalArrow: some View {
        ZStack {
            Circle()
                .fill(proximityColor.opacity(0.08))
                .frame(width: 160, height: 160)

            VStack(spacing: 2) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(proximityColor)
                    .shadow(color: proximityColor.opacity(0.5), radius: 12)

                VStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(proximityColor.opacity(chevronOpacity(index: i)))
                            .animation(.easeInOut(duration: 0.3), value: chevronPhase)
                    }
                }
            }
            .rotationEffect(.degrees(arrowDegrees))
            .animation(.interpolatingSpring(stiffness: 40, damping: 8), value: arrowDegrees)
        }
    }

    private func chevronOpacity(index: Int) -> Double {
        switch (chevronPhase + index) % 3 {
        case 0: return 0.95
        case 1: return 0.50
        default: return 0.18
        }
    }

    // MARK: - Haptics

    private func fireProximityHaptic() {
        guard let dist = distanceToTarget else { return }
        let intervalTicks: Int
        switch dist {
        case ..<10:  intervalTicks = 1
        case ..<25:  intervalTicks = 2
        case ..<50:  intervalTicks = 3
        case ..<100: intervalTicks = 6
        default:     return
        }
        guard hapticTick % intervalTicks == 0 else { return }
        switch dist {
        case ..<15:  HapticEngine.impact(.heavy)
        case ..<40:  HapticEngine.impact(.medium)
        default:     HapticEngine.impact(.light)
        }
    }

    // MARK: - Appearance

    private var proximityColor: Color {
        guard let dist = distanceToTarget else { return BrandTokens.Color.graniteMist }
        switch dist {
        case ..<10:  return .red
        case ..<25:  return BrandTokens.Color.magma
        case ..<50:  return .orange
        case ..<100: return .yellow
        default:     return BrandTokens.Color.graniteMist
        }
    }

    private var proximityLabel: String {
        guard let dist = distanceToTarget else { return "Searching …" }
        switch dist {
        case ..<10:  return "You're there!"
        case ..<25:  return "Red hot!"
        case ..<50:  return "Getting warmer …"
        case ..<100: return "Follow the arrow"
        default:     return "Keep going"
        }
    }

    private var destinationTitle: String {
        switch destination {
        case .chelius:          return "Find Chelius"
        case .tool(.hammer):    return "Find the Hammer"
        case .tool(.lupe):      return "Find the Magnifying Glass"
        case .tool(.notizbuch): return "Find the Field Notebook"
        case .stone:            return "To the Stone"
        }
    }

    private var arrivalButtonTitle: String {
        switch destination {
        case .stone: return "I'm here"
        default:     return "Open AR"
        }
    }

    // MARK: - Distance Formatting

    /// Beyond this distance the user is clearly not at the Felsenmeer.
    private let farAwayThreshold: CLLocationDistance = 2_000

    private func formattedDistance(_ dist: CLLocationDistance) -> String {
        switch dist {
        case ..<1_000:
            return String(format: "%.0f m to go", dist)
        case ..<10_000:
            return String(format: "%.1f km to go", dist / 1_000)
        default:
            return String(format: "%.0f km to go", dist / 1_000)
        }
    }
}
