import ARKit
import SwiftUI

/// Shown after the user collects both the hammer and the loupe.
/// Chelius unrolls his hand-drawn map on the real ground in AR (2D map
/// fallback where AR is unavailable, e.g. the simulator), then the user
/// starts the journey.
struct MapRevealView: View {

    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var store = ProgressStore.shared
    @StateObject private var arController = ARSceneController()

    private let arSupported = ARWorldTrackingConfiguration.isSupported

    @State private var lineIndex      = 0
    @State private var showMap        = false
    @State private var showButton     = false
    @State private var showToolBanner = false
    @State private var mapPlacedBurst = 0

    private let dialogLines: [(text: String, duration: TimeInterval)] = [
        ("Excellent work! You've found both tools.",                                       5.5),   // audio 5.0s
        ("Now I remember — I examined a remarkable stone near the Felsenmeer.",           8.0),   // audio 7.4s
        ("A stone unlike any other I've found here. Follow this map — you'll see for yourself.", 9.0), // regenerated voice-map-3, runs 8.36s
    ]

    var body: some View {
        ZStack {
            if arSupported {
                ARExperienceView(mode: .mapReveal, controller: arController)
                    .ignoresSafeArea()
            } else {
                BrandTokens.Color.sediment.ignoresSafeArea()
            }

            // Scan hint until the map lands on the ground
            if arSupported && !arController.hasFoundTarget {
                VStack {
                    Spacer()
                    Text("Point your camera at the ground —\nChelius unrolls his map.")
                        .font(.system(.callout, design: .serif).italic())
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .multilineTextAlignment(.center)
                        .padding(BrandTokens.Space.s4)
                        .background(
                            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                                .fill(BrandTokens.Color.sediment.opacity(0.75))
                        )
                        .padding(.bottom, BrandTokens.Space.s9)
                }
                .transition(.opacity)
            }

            VStack(spacing: 0) {

                // Chelius dialogue bubbles (each line is voiced)
                if lineIndex < dialogLines.count {
                    let line = dialogLines[lineIndex]
                    // Real audio length, hardcoded duration only as fallback
                    // — same fix as CheliusMeetingView, prevents the next
                    // line's playVoice() from killing this one mid-sentence.
                    let liveDuration = (SoundEngine.shared.duration(of: "voice-map-\(lineIndex + 1)")
                                        ?? line.duration) + 0.6
                    DialogueBubbleView(text: line.text, duration: liveDuration) {
                        lineIndex += 1
                        if lineIndex >= 1 {
                            withAnimation(BrandTokens.Motion.standard) { showToolBanner = true }
                        }
                        if lineIndex >= 2 {
                            withAnimation(BrandTokens.Motion.standard) { showMap = true }
                        }
                        if lineIndex >= dialogLines.count {
                            withAnimation(BrandTokens.Motion.standard) { showButton = true }
                        }
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.top, BrandTokens.Space.s9)
                    .id(lineIndex)
                    .transition(.opacity)
                }

                // 2D map card — fallback only; in AR the map lies on the ground
                if showMap && !arSupported {
                    mapCard
                        .padding(.horizontal, BrandTokens.Space.s5)
                        .padding(.top, BrandTokens.Space.s5)
                        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .center)))
                }

                Spacer()

                // Tool collection summary — moved down here from the top of
                // the screen, where it sat right over the AR table/map as
                // they spawned.
                if showToolBanner {
                    toolsBanner
                        .padding(.horizontal, BrandTokens.Space.s5)
                        .padding(.bottom, BrandTokens.Space.s3)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Journey button — appears after all lines finish
                if showButton {
                    VStack(spacing: BrandTokens.Space.s3) {
                        BrassDivider()
                            .padding(.horizontal, BrandTokens.Space.s5)

                        BrassButton(title: "Begin the Journey", systemImage: "figure.walk") {
                            coordinator.startStoneJourney()
                        }
                        .padding(.horizontal, BrandTokens.Space.s5)
                        .padding(.bottom, BrandTokens.Space.s8)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .overlay(ParticleBurstView(preset: .goldenMotes, trigger: mapPlacedBurst,
                                   origin: .init(x: 0.5, y: 0.62)))
        .animation(BrandTokens.Motion.standard, value: showMap)
        .animation(BrandTokens.Motion.standard, value: showButton)
        .animation(BrandTokens.Motion.standard, value: lineIndex)
        .animation(BrandTokens.Motion.standard, value: arController.hasFoundTarget)
        .preferredColorScheme(.dark)
        .onAppear {
            SoundEngine.shared.playVoice("voice-map-1", volume: 1.0)
        }
        .onChange(of: lineIndex) { _, idx in
            guard idx < dialogLines.count else { return }
            SoundEngine.shared.playVoice("voice-map-\(idx + 1)", volume: 1.0)
        }
        .onChange(of: arController.hasFoundTarget) { _, placed in
            guard placed else { return }
            HapticEngine.impact(.medium)
            SoundEngine.shared.play("ar-place", volume: 0.9)
            mapPlacedBurst += 1
        }
    }

    // MARK: - Tools Collected Banner

    private var toolsBanner: some View {
        HStack(spacing: BrandTokens.Space.s3) {
            toolChip(icon: "hammer.fill", name: "Geologist's Hammer", collected: store.progress.collectedToolIDs.contains("hammer"))
            toolChip(icon: "magnifyingglass.circle.fill", name: "Magnifying Glass", collected: store.progress.collectedToolIDs.contains("lupe"))
        }
    }

    private func toolChip(icon: String, name: String, collected: Bool) -> some View {
        HStack(spacing: BrandTokens.Space.s2) {
            Image(systemName: collected ? icon : "questionmark.circle")
                .font(.system(size: 18))
                .foregroundStyle(collected ? BrandTokens.Color.brass : BrandTokens.Color.graniteMist)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(BrandTokens.Typeface.caption.weight(.bold))
                    .foregroundStyle(collected ? BrandTokens.Color.parchment : BrandTokens.Color.graniteMist)
                HStack(spacing: 4) {
                    Image(systemName: collected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 10))
                        .foregroundStyle(collected ? BrandTokens.Color.brass : BrandTokens.Color.graniteMist)
                    Text(collected ? "Collected" : "Missing")
                        .font(.system(size: 16, design: .serif))
                        .foregroundStyle(collected ? BrandTokens.Color.brass : BrandTokens.Color.graniteMist)
                }
            }
        }
        .padding(.horizontal, BrandTokens.Space.s3)
        .padding(.vertical, BrandTokens.Space.s2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.quartzSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                        .stroke(collected ? BrandTokens.Color.brass.opacity(0.35) : Color.gray.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Map Card

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
            // Label
            HStack(spacing: BrandTokens.Space.s2) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(BrandTokens.Color.magma)
                Text("Felsenmeer · Lautertal")
                    .font(BrandTokens.Typeface.caption.weight(.semibold))
                    .tracking(1.5)
                    .textCase(.uppercase)
                    .foregroundStyle(BrandTokens.Color.brass)
            }

            // Illustrated old-style map
            IllustratedMapView()
                .frame(height: 280)
                .cornerRadius(BrandTokens.Radius.card)
                .allowsHitTesting(false)

            // Caption
            Text("Follow the marker to find the melaquartz diorite.")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
                .multilineTextAlignment(.leading)
        }
        .padding(BrandTokens.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.sediment.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                        .stroke(BrandTokens.Color.brass.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

// MARK: - Illustrated Map

/// A hand-drawn, parchment-style illustrated map showing the Felsenmeer area.
/// Drawn entirely with SwiftUI Canvas — no external images needed.
/// Internal (not private): MapEntityBuilder renders it offscreen as the
/// texture for the AR map sheet.
struct IllustratedMapView: View {

    @State private var pinBounce = false
    @State private var pathProgress: CGFloat = 0

    var body: some View {
        ZStack {
            // Parchment background with aged texture
            Canvas { ctx, size in
                // Base parchment
                ctx.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(Color(red: 0.87, green: 0.78, blue: 0.60))
                )

                // Aged edge vignette — four gradient strips
                let edgeW: CGFloat = size.width * 0.18
                let edgeH: CGFloat = size.height * 0.20
                let edgeColor = Color(red: 0.52, green: 0.40, blue: 0.22).opacity(0.45)
                ctx.fill(Path { p in
                    p.addRect(CGRect(x: 0, y: 0, width: edgeW, height: size.height))
                    p.addRect(CGRect(x: size.width - edgeW, y: 0, width: edgeW, height: size.height))
                    p.addRect(CGRect(x: 0, y: 0, width: size.width, height: edgeH))
                    p.addRect(CGRect(x: 0, y: size.height - edgeH, width: size.width, height: edgeH))
                }, with: .color(edgeColor))

                // Illustrated forest patches (clusters of tree symbols)
                let treeColor = Color(red: 0.22, green: 0.34, blue: 0.18).opacity(0.75)
                let treeTrunks = Color(red: 0.30, green: 0.18, blue: 0.09).opacity(0.65)

                let treeCenters: [(CGFloat, CGFloat)] = [
                    (0.13, 0.28), (0.20, 0.35), (0.16, 0.45),
                    (0.78, 0.22), (0.85, 0.30), (0.80, 0.40),
                    (0.55, 0.15), (0.62, 0.22),
                    (0.10, 0.65), (0.18, 0.72),
                    (0.75, 0.68), (0.82, 0.75)
                ]
                for (fx, fy) in treeCenters {
                    let cx = size.width * fx
                    let cy = size.height * fy
                    let r: CGFloat = size.width * 0.032
                    // Canopy
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: cx - r, y: cy - r * 1.5, width: r * 2, height: r * 2.2)),
                        with: .color(treeColor)
                    )
                    // Trunk
                    ctx.fill(
                        Path(CGRect(x: cx - r * 0.18, y: cy - r * 0.35 + r * 2.2 * 0.5,
                                    width: r * 0.36, height: r * 0.55)),
                        with: .color(treeTrunks)
                    )
                }

                // River / path — a wavy hand-drawn line
                let riverColor = Color(red: 0.28, green: 0.46, blue: 0.64).opacity(0.75)
                var river = Path()
                river.move(to: CGPoint(x: size.width * 0.05, y: size.height * 0.52))
                river.addCurve(
                    to: CGPoint(x: size.width * 0.95, y: size.height * 0.60),
                    control1: CGPoint(x: size.width * 0.30, y: size.height * 0.38),
                    control2: CGPoint(x: size.width * 0.65, y: size.height * 0.72)
                )
                ctx.stroke(river, with: .color(riverColor),
                           style: StrokeStyle(lineWidth: 4.5, lineCap: .round))

                // (Dotted walking path is drawn as an animated overlay — see WalkingPathShape)

                // Rock field symbol near stone pin (small hatched squares)
                let rockColor = Color(red: 0.38, green: 0.33, blue: 0.29).opacity(0.80)
                let rockCenters: [(CGFloat, CGFloat)] = [
                    (0.60, 0.48), (0.66, 0.44), (0.63, 0.42), (0.69, 0.50)
                ]
                for (rx, ry) in rockCenters {
                    let rcx = size.width * rx
                    let rcy = size.height * ry
                    let rs: CGFloat = size.width * 0.022
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: rcx - rs, y: rcy - rs * 0.65,
                                               width: rs * 2, height: rs * 1.3)),
                        with: .color(rockColor)
                    )
                }

                // Outer decorative border — double line
                let borderInset: CGFloat = 6
                let borderColor = Color(red: 0.30, green: 0.20, blue: 0.08)
                ctx.stroke(
                    Path(CGRect(x: borderInset, y: borderInset,
                                width: size.width - borderInset * 2,
                                height: size.height - borderInset * 2)),
                    with: .color(borderColor.opacity(0.95)),
                    style: StrokeStyle(lineWidth: 3)
                )
                ctx.stroke(
                    Path(CGRect(x: borderInset + 4, y: borderInset + 4,
                                width: size.width - (borderInset + 4) * 2,
                                height: size.height - (borderInset + 4) * 2)),
                    with: .color(borderColor.opacity(0.45)),
                    style: StrokeStyle(lineWidth: 1)
                )

                // Compass rose (top-right corner)
                let cr = CGPoint(x: size.width * 0.88, y: size.height * 0.14)
                let compassR: CGFloat = size.width * 0.048
                let compassColor = Color(red: 0.35, green: 0.25, blue: 0.12)
                for angle in [0.0, 90.0, 180.0, 270.0] {
                    let rad = CGFloat(angle * .pi / 180)
                    let tip = CGPoint(x: cr.x + sin(rad) * compassR,
                                     y: cr.y - cos(rad) * compassR)
                    let left = CGPoint(x: cr.x + sin(rad - .pi * 0.5) * compassR * 0.28,
                                      y: cr.y - cos(rad - .pi * 0.5) * compassR * 0.28)
                    let right = CGPoint(x: cr.x + sin(rad + .pi * 0.5) * compassR * 0.28,
                                       y: cr.y - cos(rad + .pi * 0.5) * compassR * 0.28)
                    var arrow = Path()
                    arrow.move(to: tip)
                    arrow.addLine(to: left)
                    arrow.addLine(to: cr)
                    arrow.addLine(to: right)
                    arrow.closeSubpath()
                    ctx.fill(arrow, with: .color(
                        angle == 0
                        ? compassColor.opacity(0.85)        // North — darker
                        : compassColor.opacity(0.42)
                    ))
                }

                // "N" label above compass
                // (canvas text rendering — use SwiftUI overlay instead)
            }

            // Dotted walking path — draws itself from the start point up to the pin
            WalkingPathShape()
                .trim(from: 0, to: pathProgress)
                .stroke(
                    Color(red: 0.42, green: 0.30, blue: 0.18).opacity(0.55),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 5])
                )

            // "N" label for compass
            VStack {
                HStack {
                    Spacer()
                    Text("N")
                        .font(.system(size: 9, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.28, green: 0.18, blue: 0.08))
                        .offset(x: -18, y: 10)
                }
                Spacer()
            }

            // Felsenmeer label
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("FELSENMEER")
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .tracking(2.5)
                        .foregroundStyle(Color(red: 0.28, green: 0.18, blue: 0.08))
                        .offset(x: -28, y: -55)
                }
            }

            // Lautertal label along the river (west side)
            GeometryReader { geo in
                Text("LAUTERTAL")
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundStyle(Color(red: 0.18, green: 0.30, blue: 0.42))
                    .position(x: geo.size.width * 0.18, y: geo.size.height * 0.56)
            }

            // "You are here" — the walker's position at the start of the
            // dotted route, anchoring the map to the real journey.
            GeometryReader { geo in
                VStack(spacing: 2) {
                    Image(systemName: "figure.walk.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(red: 0.20, green: 0.32, blue: 0.55))
                        .background(Circle().fill(Color(red: 0.94, green: 0.88, blue: 0.72)))
                        .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
                    Text("You are here")
                        .font(.system(size: 7, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.16, green: 0.22, blue: 0.36))
                        .padding(.horizontal, 3)
                        .padding(.vertical, 1.5)
                        .background(Color(red: 0.94, green: 0.88, blue: 0.72).opacity(0.9))
                        .cornerRadius(3)
                }
                .position(x: geo.size.width * 0.48, y: geo.size.height * 0.84)
            }

            // Animated location pin at stone site (~63%, 45% of map)
            GeometryReader { geo in
                VStack(spacing: 2) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color(red: 0.72, green: 0.18, blue: 0.10))
                        .shadow(color: .black.opacity(0.3), radius: 2, y: 2)
                        .scaleEffect(pinBounce ? 1.18 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.85).repeatForever(autoreverses: true),
                            value: pinBounce
                        )
                    Text("The Stone")
                        .font(.system(size: 8, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.20, green: 0.13, blue: 0.06))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color(red: 0.94, green: 0.88, blue: 0.72).opacity(0.90))
                        .cornerRadius(3)
                }
                .position(x: geo.size.width * 0.63, y: geo.size.height * 0.46)
            }
        }
        .onAppear {
            pinBounce = true
            withAnimation(.easeInOut(duration: 1.5).delay(0.35)) {
                pathProgress = 1
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(red: 0.52, green: 0.38, blue: 0.18).opacity(0.4), lineWidth: 1)
        )
    }
}

/// The dotted walking route on the illustrated map. Starts inside the lower map
/// area and ends right beneath the stone pin (positioned at 63% / 46%), so it
/// can be revealed start-to-pin with `.trim`.
private struct WalkingPathShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.48, y: rect.height * 0.82))
        p.addCurve(
            to: CGPoint(x: rect.width * 0.63, y: rect.height * 0.50),
            control1: CGPoint(x: rect.width * 0.46, y: rect.height * 0.70),
            control2: CGPoint(x: rect.width * 0.58, y: rect.height * 0.60)
        )
        return p
    }
}
