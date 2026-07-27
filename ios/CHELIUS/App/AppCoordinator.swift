import SwiftUI
import CoreLocation

/// Central navigation controller.
/// Views drive transitions by calling coordinator methods; all state lives here.
@MainActor
final class AppCoordinator: ObservableObject {

    // MARK: - Navigation
    @Published var screen: Screen = AppCoordinator.devStartScreen ?? .splash

    /// DEV: jump directly to a screen via environment variable, e.g.
    /// `SIMCTL_CHILD_DEV_SCREEN=notebook xcrun simctl launch booted ai.zebra.chelius`
    private static var devStartScreen: Screen? {
        switch ProcessInfo.processInfo.environment["DEV_SCREEN"] {
        case "studioIntro":     return .studioIntro
        case "permissions":     return .permissions
        case "geoparkAgreement": return .geoparkAgreement
        case "introCutscene":   return .introCutscene
        case "notebook":        return .notebook
        case "fieldStudy":      return .fieldStudy
        case "mapReveal":       return .mapReveal
        case "walkingToStone":  return .walkingToStone
        case "hammerMinigame":  return .hammerMinigame
        case "belonging":       return .belonging
        case "outro":           return .outro
        case "gallery":         return .gallery
        case "settings":        return .settings
        case "shareCard":       return .shareCard
        case "arToolFinderHammer": return .arToolFinder(.hammer)
        case "cheliusMeeting":  return .cheliusMeeting
        default:                return nil
        }
    }

    enum Screen: Equatable {
        // Onboarding
        case splash
        case studioIntro
        case permissions
        case geoparkAgreement
        case introCutscene

        // New experience flow
        case walkingToChelius
        case cheliusMeeting
        case walkingToTool(ToolKind)
        case arToolFinder(ToolKind)
        case mapReveal              // shown after both tools collected
        case walkingToStone
        case hammerMinigame
        case lupeMinigame
        case notebook
        case fieldStudy   // AR: Chelius's study table with mineral annotations

        // Post-experience
        case belonging
        case outro
        case gallery
        case settings
        case credits
        case shareCard
    }

    // MARK: - Experience Data
    @Published var currentArtifact: Artifact?
    /// Where the field-study AR screen returns to (notebook by default;
    /// the gallery sets this when re-opening the study table).
    var fieldStudyReturn: Screen = .notebook
    @Published var collectedArtifacts: [Artifact] = []

    /// Geographic waypoints for the experience walk.
    /// Initially set to Felsenmeer coordinates; replaced dynamically when the user
    /// places Chelius via `anchorMarkersToStartLocation(_:)`.
    @Published var markers: [Marker] = [
        Marker(id: "chelius-start",
               name: "Meeting Point Chelius",
               artifactID: nil,
               toolID: nil,
               latitude:  49.6078,
               longitude:  8.7155,
               isVisited: false),
        Marker(id: "hammer",
               name: "The Hammer",
               artifactID: nil,
               toolID: "hammer",
               latitude:  49.6083,
               longitude:  8.7162,
               isVisited: false),
        Marker(id: "lupe",
               name: "The Magnifying Glass",
               artifactID: nil,
               toolID: "lupe",
               latitude:  49.6087,
               longitude:  8.7168,
               isVisited: false),
        Marker(id: "stone-melaquarzdiorit",
               name: "Melaquartz Diorite",
               artifactID: "melaquarzdiorit",
               toolID: nil,
               latitude:  49.6092,
               longitude:  8.7174,
               isVisited: false),
    ]

    /// Recalculates all marker coordinates relative to where the user is standing
    /// when they first place Chelius.  This makes the experience work anywhere in
    /// the world (not only at the Felsenmeer) and ensures the WalkingView always
    /// starts from the user's actual position.
    ///
    /// Offsets (distance / bearing) are chosen for a realistic short field-walk:
    ///   • Hammer : 40 m, bearing  45° (north-east)
    ///   • Lupe   : 70 m, bearing  90° (east)
    ///   • Stone  : 120 m, bearing 135° (south-east)
    func anchorMarkersToStartLocation(_ start: CLLocationCoordinate2D) {
        markers = [
            Marker(id: "chelius-start",
                   name: "Meeting Point Chelius",
                   artifactID: nil, toolID: nil,
                   latitude:  start.latitude,
                   longitude: start.longitude,
                   isVisited: true),
            Marker(id: "hammer",
                   name: "The Hammer",
                   artifactID: nil, toolID: "hammer",
                   latitude:  coordinate(from: start, bearing: 45,  distance: 40).latitude,
                   longitude: coordinate(from: start, bearing: 45,  distance: 40).longitude,
                   isVisited: false),
            Marker(id: "lupe",
                   name: "The Magnifying Glass",
                   artifactID: nil, toolID: "lupe",
                   latitude:  coordinate(from: start, bearing: 90,  distance: 70).latitude,
                   longitude: coordinate(from: start, bearing: 90,  distance: 70).longitude,
                   isVisited: false),
            Marker(id: "stone-melaquarzdiorit",
                   name: "Melaquartz Diorite",
                   artifactID: "melaquarzdiorit", toolID: nil,
                   latitude:  coordinate(from: start, bearing: 135, distance: 120).latitude,
                   longitude: coordinate(from: start, bearing: 135, distance: 120).longitude,
                   isVisited: false),
        ]
    }

    /// Calculates a destination coordinate from a start point, bearing (degrees from north),
    /// and distance (metres) using the spherical-earth haversine offset formula.
    private func coordinate(from start: CLLocationCoordinate2D,
                            bearing: Double,
                            distance: Double) -> CLLocationCoordinate2D {
        let earthRadius = 6_371_000.0  // metres
        let lat1 = start.latitude  * .pi / 180
        let lon1 = start.longitude * .pi / 180
        let brng = bearing * .pi / 180
        let d    = distance / earthRadius

        let lat2 = asin(sin(lat1) * cos(d) + cos(lat1) * sin(d) * cos(brng))
        let lon2 = lon1 + atan2(sin(brng) * sin(d) * cos(lat1),
                                cos(d) - sin(lat1) * sin(lat2))
        return CLLocationCoordinate2D(latitude: lat2 * 180 / .pi,
                                      longitude: lon2 * 180 / .pi)
    }

    // MARK: - Outro Properties

    /// Geology paragraph shown on the outro diary page.
    var outroContextParagraph: String? {
        guard let ctx = currentArtifact?.geologicalContext, !ctx.isEmpty else {
            return standInParagraph
        }
        return ctx
    }

    /// `true` when the paragraph is placeholder copy, not final editorial text.
    var outroContextParagraphIsStandIn: Bool {
        guard let ctx = currentArtifact?.geologicalContext, !ctx.isEmpty else { return true }
        return false
    }

    private let standInParagraph =
        "The Felsenmeer near Lautertal is one of the most impressive geotopes in the Odenwald. " +
        "Around 340 million years ago, magma solidified deep in the Earth's crust here into dark " +
        "quartz diorite. Woolsack weathering rounded the blocks, and during the last ice age " +
        "they slid down the slope of the Felsberg as a massive block field."

    // MARK: - Navigation Actions

    func enterGallery() {
        withAnimation(BrandTokens.Motion.standard) { screen = .gallery }
    }

    func enterSettings() {
        withAnimation(BrandTokens.Motion.standard) { screen = .settings }
    }

    func enterCredits() {
        withAnimation(BrandTokens.Motion.standard) { screen = .credits }
    }

    func startExperience() {
        let progress = ProgressStore.shared.progress
        switch progress.currentPhase {
        case .cheliusMeeting:
            // Fresh start — place Chelius immediately where the user is (no GPS walk)
            withAnimation(BrandTokens.Motion.standard) { screen = .cheliusMeeting }
        case .outro:
            // Game completed — reset so the user can experience it again
            ProgressStore.shared.reset()
            withAnimation(BrandTokens.Motion.standard) { screen = .cheliusMeeting }
        default:
            // Mid-experience — resume where they left off
            resumeFromProgress()
        }
    }

    func advance(to newScreen: Screen) {
        withAnimation(BrandTokens.Motion.standard) { screen = newScreen }
    }

    // MARK: - Progress Integration

    /// Restore the app to the correct screen based on saved game progress.
    func resumeFromProgress() {
        let progress = ProgressStore.shared.progress
        switch progress.currentPhase {
        case .cheliusMeeting:
            screen = .cheliusMeeting
        case .notebookGift:
            screen = .cheliusMeeting
        case .walkingToHammer, .hammerFound:
            screen = .arToolFinder(.hammer)
        case .walkingToLupe, .lupeFound:
            screen = .arToolFinder(.lupe)
        case .mapReveal:
            screen = .mapReveal
        case .walkingToStone:
            screen = Self.demoMode ? .hammerMinigame : .walkingToStone
        case .stoneRevealed:
            screen = .hammerMinigame
        case .hammerMinigame:
            screen = .hammerMinigame
        case .lupeMinigame:
            screen = .lupeMinigame
        case .outro:
            screen = .gallery
        }
    }

    /// Collect a tool and advance directly to the next AR tool finder (no walking step).
    func collectTool(_ tool: Tool) {
        ProgressStore.shared.collectTool(tool)
        switch tool.kind {
        case .hammer:
            ProgressStore.shared.update { $0.currentPhase = .lupeFound }
            advance(to: .arToolFinder(.lupe))
        case .lupe:
            ProgressStore.shared.update { $0.currentPhase = .mapReveal }
            advance(to: .mapReveal)
        case .notizbuch:
            ProgressStore.shared.update { $0.currentPhase = .hammerFound }
            advance(to: .arToolFinder(.hammer))
        }
    }

    /// Demo mode: the experience is presented in a single room, so the GPS
    /// walking segment is skipped — the stone appears right where the app
    /// was started. Set to false to restore the on-site hike at Felsenmeer.
    static let demoMode = true

    func startStoneJourney() {
        if Self.demoMode {
            ProgressStore.shared.update { $0.currentPhase = .hammerMinigame }
            advance(to: .hammerMinigame)
        } else {
            ProgressStore.shared.update { $0.currentPhase = .walkingToStone }
            advance(to: .walkingToStone)
        }
    }

    func completeHammerMinigame() {
        // The stone is the walker's the moment it cracks open.
        ProgressStore.shared.collectArtifact("prized-stone")
        ProgressStore.shared.update { $0.currentPhase = .lupeMinigame }
        advance(to: .lupeMinigame)
    }

    func completeLupeMinigame() {
        // Mark the found stone as the current artifact so BelongingCardView can display it
        ProgressStore.shared.collectArtifact("prized-stone")
        if var stone = BelongingsCatalog.artifact("prized-stone") {
            stone.isCollected = true
            currentArtifact = stone
        }
        ProgressStore.shared.update { $0.currentPhase = .outro }
        advance(to: .belonging)
    }
}
