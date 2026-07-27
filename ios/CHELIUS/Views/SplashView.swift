import SwiftUI
import SceneKit

/// Cinematic cover / title screen — the first thing the user sees.
/// Story-game feel: atmospheric backdrop, title, an inviting start button,
/// and a film-trailer "developed together with" credit block.
///
/// Artwork: drop a `cover-art` image into the asset catalog and it is used
/// automatically as the full-bleed backdrop; until then a hand-built
/// atmospheric backdrop stands in (see `CoverBackdrop`).
struct SplashView: View {
    @EnvironmentObject private var coord: AppCoordinator

    @State private var emblemAppeared  = false
    @State private var titleAppeared   = false
    @State private var bodyAppeared    = false
    @State private var ctaAppeared     = false
    @State private var creditsAppeared = false

    var body: some View {
        ZStack {
            CoverBackdrop()
                .ignoresSafeArea()

            // Live 3D hero — the real Chelius avatar, rim-lit over the mist.
            CheliusHeroView()
                .ignoresSafeArea()
                .opacity(emblemAppeared ? 1 : 0)
                .animation(.easeOut(duration: 1.1), value: emblemAppeared)
                .allowsHitTesting(false)

            // Fog veil in front of the hero — sinks him deeper into the mist.
            CoverFog()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: BrandTokens.Space.s2)

                // Overline — moved further up
                Text("ODENWALD · 1888")
                    .font(.system(size: 17, design: .serif).weight(.bold))
                    .tracking(4)
                    .foregroundStyle(BrandTokens.Color.brass)
                    .shadow(color: .black.opacity(0.7), radius: 6)
                    .padding(.top, BrandTokens.Space.s3)
                    .opacity(titleAppeared ? 1 : 0)

                // Title — "Discover with CHELIUS", both lines a touch bigger
                VStack(spacing: BrandTokens.Space.s1) {
                    Text("Discover with")
                        .font(.system(size: 29, design: .serif).weight(.light))
                        .tracking(1)
                        .foregroundStyle(BrandTokens.Color.parchment.opacity(0.92))

                    Text("CHELIUS")
                        .font(.system(size: 54, design: .serif).weight(.medium))
                        .tracking(8)
                        .foregroundStyle(BrandTokens.Color.parchment)
                        // Compensate optical shift from trailing tracking
                        .padding(.leading, 8)
                }
                .padding(.top, BrandTokens.Space.s2)
                .shadow(color: .black.opacity(0.65), radius: 10)
                .opacity(titleAppeared ? 1 : 0)
                .offset(y: titleAppeared ? 0 : 12)

                Spacer(minLength: BrandTokens.Space.s6)

                // Start button
                BrassButton(title: "Enter the Odenwald", systemImage: "arrow.right") {
                    coord.advance(to: .studioIntro)
                }
                .frame(maxWidth: 260)
                .opacity(ctaAppeared ? 1 : 0)
                .offset(y: ctaAppeared ? 0 : 16)

                // Film-trailer credit block
                VStack(spacing: BrandTokens.Space.s2) {
                    Text("DEVELOPED TOGETHER WITH")
                        .font(.system(size: 15, weight: .bold))
                        .tracking(2.5)
                        .foregroundStyle(BrandTokens.Color.brass.opacity(0.85))

                    PartnerLogoBar(logoHeight: 40, sdgSize: 32, singleRow: true)
                }
                .padding(.top, BrandTokens.Space.s6)
                .padding(.bottom, BrandTokens.Space.s5)
                .opacity(creditsAppeared ? 1 : 0)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { runIntro() }
    }

    /// Staggered cinematic reveal — no auto-advance; the user starts on tap.
    private func runIntro() {
        withAnimation(.easeOut(duration: 0.8))            { emblemAppeared  = true }
        withAnimation(.easeOut(duration: 0.8).delay(0.3)) { titleAppeared   = true }
        withAnimation(.easeOut(duration: 0.8).delay(0.7)) { bodyAppeared    = true }
        withAnimation(.easeOut(duration: 0.7).delay(1.1)) { ctaAppeared     = true }
        withAnimation(.easeOut(duration: 0.7).delay(1.4)) { creditsAppeared = true }
    }
}

/// Full-bleed cover backdrop. Uses a `cover-art` catalog image when present,
/// otherwise renders a hand-built atmospheric dawn-over-the-Felsenmeer scene
/// so the screen already looks intentional before real key-art exists.
private struct CoverBackdrop: View {
    private var hasArt: Bool { UIImage(named: "cover-art") != nil }

    var body: some View {
        ZStack {
            if hasArt {
                Image("cover-art")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                // Legibility scrim: darken top and bottom, keep the middle open.
                LinearGradient(
                    colors: [
                        BrandTokens.Color.sediment.opacity(0.85),
                        BrandTokens.Color.sediment.opacity(0.15),
                        BrandTokens.Color.sediment.opacity(0.45),
                        BrandTokens.Color.sediment.opacity(0.92)
                    ],
                    startPoint: .top, endPoint: .bottom
                )
            } else {
                codedScene
            }
        }
    }

    /// Layered stand-in: vertical earth gradient + a low warm dawn glow +
    /// soft mist bands + vignette. Reads as an atmospheric title card.
    private var codedScene: some View {
        ZStack {
            LinearGradient(
                colors: [
                    SwiftUI.Color(red: 0.09, green: 0.08, blue: 0.07),
                    BrandTokens.Color.sediment,
                    BrandTokens.Color.quartzSurface,
                    SwiftUI.Color(red: 0.24, green: 0.17, blue: 0.11)
                ],
                startPoint: .top, endPoint: .bottom
            )

            // Warm dawn glow low on the horizon (the loupe light / sunrise)
            RadialGradient(
                colors: [BrandTokens.Color.brass.opacity(0.42), .clear],
                center: .init(x: 0.5, y: 0.72),
                startRadius: 8, endRadius: 460
            )
            .blendMode(.screen)

            // Two soft mist bands drifting across the lower third
            Ellipse()
                .fill(BrandTokens.Color.parchment.opacity(0.06))
                .frame(width: 620, height: 150)
                .blur(radius: 40)
                .offset(y: 150)
            Ellipse()
                .fill(BrandTokens.Color.brass.opacity(0.05))
                .frame(width: 520, height: 120)
                .blur(radius: 36)
                .offset(y: 280)

            // Vignette
            RadialGradient(
                colors: [.clear, BrandTokens.Color.sediment.opacity(0.75)],
                center: .center, startRadius: 240, endRadius: 640
            )
        }
    }
}

/// Drifting fog veil layered in front of the 3D hero so Chelius reads as
/// standing deep in morning mist rather than on a bare stage.
private struct CoverFog: View {
    var body: some View {
        ZStack {
            // Deeper scrims than before — the hero was reading too bright/
            // clean against the text. Grey fog bank now covers him more
            // fully so the title stays legible over him, not just around him.
            LinearGradient(
                colors: [
                    BrandTokens.Color.sediment.opacity(0.68),
                    BrandTokens.Color.sediment.opacity(0.30),
                    BrandTokens.Color.sediment.opacity(0.50),
                    BrandTokens.Color.sediment.opacity(0.94)
                ],
                startPoint: .top, endPoint: .bottom
            )
            // Grey fog bank drifting mid-frame, right where the hero stands.
            Ellipse()
                .fill(BrandTokens.Color.graniteMist.opacity(0.24))
                .frame(width: 820, height: 340)
                .blur(radius: 80)
                .offset(y: 60)
            Ellipse()
                .fill(BrandTokens.Color.graniteMist.opacity(0.16))
                .frame(width: 700, height: 260)
                .blur(radius: 60)
                .offset(y: 160)
            // Edge vignette sinks him deeper into the dark mist
            RadialGradient(
                colors: [.clear, BrandTokens.Color.sediment.opacity(0.78)],
                center: .center, startRadius: 160, endRadius: 600
            )
        }
    }
}

/// Live 3D cover hero: the real Chelius USDZ avatar, rim-lit and slowly
/// turning over the atmospheric backdrop. Transparent background so the mist
/// and glow behind show through. Non-interactive.
private struct CheliusHeroView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.isOpaque = false
        view.antialiasingMode = .multisampling2X
        view.rendersContinuously = true

        let scene = SCNScene()
        view.scene = scene

        // Plain, normal standing idle for the title screen (not the drunk
        // sway — that's reserved for the calmer talk-loop in CheliusMeeting).
        let avatar = CheliusAvatarBuilder.loadAnimation(named: "Meshy_AI_Animation_Breathing_Idle")
            ?? CheliusAvatarBuilder.buildAvatar()

        // Smaller, further-back figure — a lone silhouette in the mist, not
        // a looming close-up.
        let avatarScale: Float = 0.46
        avatar.scale = SCNVector3(avatarScale, avatarScale, avatarScale)

        // No bounds-based centering: `SCNReferenceNode.boundingBox` reports
        // the BIND pose (same gotcha as the earlier floating bugs), not the
        // actually-playing Breathing Idle pose — with his satchel bag
        // hanging off one hip, centering on the wrong pose's bounds is
        // exactly what pushed him off-axis. The Mixamo rig's root is
        // already centered at local x/z = 0; trust that instead.
        avatar.position.x = 0
        avatar.position.z = 0

        // Everything shares the same floor plane (y = 0) at the pivot's
        // origin: Chelius, the table and the stone all sit on it, just
        // offset in X/Z, so nothing floats relative to the others.
        let pivot = SCNNode()
        pivot.addChildNode(avatar)
        pivot.position = SCNVector3(0, 0, -0.3)
        scene.rootNode.addChildNode(pivot)

        // Slow turntable reveal.
        pivot.runAction(.repeatForever(
            .rotateBy(x: 0, y: CGFloat(Float.pi * 2), z: 0, duration: 24)
        ))

        // Small background props — the field table and the melaquartz
        // stone, set back and to the side so Chelius reads as standing in
        // an actual scene rather than an empty void. Static (not on the
        // turntable pivot), scaled down and dimmed by the fog/vignette.
        // FieldTable.usdz declares upAxis="Z" and (unlike RealityKit)
        // SceneKit doesn't auto-correct that on load — without the manual
        // fix it renders lying on its side.
        if let table = loadStaticProp(named: "FieldTable", targetSize: 0.55, correctZUp: true) {
            table.position = SCNVector3(-0.95, 0, -1.4)
            table.eulerAngles.y = .pi / 7
            scene.rootNode.addChildNode(table)
        }
        if let stone = loadStaticProp(named: "melaquarzdiorite", targetSize: 0.20) {
            stone.position = SCNVector3(0.85, 0, -1.15)
            scene.rootNode.addChildNode(stone)
        }

        // Camera — pulled back so Chelius reads as a smaller, lone figure in the
        // mist, leaving clear dark space around the title and foreshadow text.
        // Target height matched to the (now smaller, ~0.8 m) avatar — the old
        // target sat above his head with the previous scale, pushing him low
        // and off-center in frame.
        let target = SCNNode()
        target.position = SCNVector3(0, 0.55, -0.3)
        scene.rootNode.addChildNode(target)

        let camera = SCNCamera()
        camera.fieldOfView = 32
        camera.wantsHDR = true
        let camNode = SCNNode()
        camNode.camera = camera
        camNode.position = SCNVector3(0, 0.85, 4.6)
        let look = SCNLookAtConstraint(target: target)
        look.isGimbalLockEnabled = true
        camNode.constraints = [look]
        scene.rootNode.addChildNode(camNode)

        // ── Moody lighting: warm brass key + cool back rim + low ambient ──
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(red: 0.28, green: 0.27, blue: 0.26, alpha: 1)
        ambient.intensity = 150
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        // Dialed way down from the original pass, which read as a glowing
        // close-up rather than a figure standing in dawn mist. Also
        // desaturated from warm brass toward a cool grey — the yellow tint
        // was reading as an actual glow, not just a lit figure.
        let key = SCNLight()
        key.type = .directional
        key.color = UIColor(red: 0.62, green: 0.60, blue: 0.58, alpha: 1)  // muted grey
        key.intensity = 300
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-Float.pi / 5, Float.pi / 6, 0)
        scene.rootNode.addChildNode(keyNode)

        // Gentle back rim for shape — kept low so he sits IN the mist, not glowing.
        let rim = SCNLight()
        rim.type = .directional
        rim.color = UIColor(red: 0.80, green: 0.86, blue: 0.98, alpha: 1)
        rim.intensity = 160
        let rimNode = SCNNode()
        rimNode.light = rim
        rimNode.eulerAngles = SCNVector3(Float.pi / 8, Float.pi * 1.15, 0)  // from behind
        scene.rootNode.addChildNode(rimNode)

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    /// Loads a static (non-animated) USDZ prop, normalized to `targetSize`
    /// (longest bounding-box axis) and floor-snapped at its own origin —
    /// used for the table/stone background dressing.
    /// - Parameter correctZUp: set for USDZs whose stage declares
    ///   `upAxis="Z"` — SceneKit (unlike RealityKit) doesn't auto-correct
    ///   that, so without this they load lying on their side.
    private func loadStaticProp(named name: String, targetSize: Float, correctZUp: Bool = false) -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let scene = try? SCNScene(url: url, options: [.checkConsistency: false]) else { return nil }
        let inner = SCNNode()
        while let child = scene.rootNode.childNodes.first {
            inner.addChildNode(child)
        }
        let container = SCNNode()
        container.addChildNode(inner)
        if correctZUp {
            inner.eulerAngles.x = -.pi / 2
        }
        let (minB, maxB) = container.boundingBox
        let extents = SCNVector3(maxB.x - minB.x, maxB.y - minB.y, maxB.z - minB.z)
        let longest = max(extents.x, max(extents.y, extents.z))
        guard longest > 0.001 else { return container }
        let scale = targetSize / longest
        container.scale = SCNVector3(scale, scale, scale)
        container.position.x -= (minB.x + maxB.x) / 2 * scale
        container.position.z -= (minB.z + maxB.z) / 2 * scale
        container.position.y -= minB.y * scale
        container.castsShadow = true
        return container
    }
}

/// Stylised brass loupe with crystal sparkles — the CHELIUS logo mark.
private struct LoupeEmblem: View {
    var body: some View {
        ZStack {
            // Outer thin ring
            Circle()
                .stroke(BrandTokens.Color.brass.opacity(0.35), lineWidth: 1)
                .frame(width: 128, height: 128)

            // Main brass ring
            Circle()
                .stroke(BrandTokens.Color.brass, lineWidth: 3)
                .frame(width: 104, height: 104)

            // Loupe
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(BrandTokens.Color.parchment)

            // Crystal sparkles
            Image(systemName: "sparkle")
                .font(.system(size: 14))
                .foregroundStyle(BrandTokens.Color.brass)
                .offset(x: 44, y: -40)
            Image(systemName: "sparkle")
                .font(.system(size: 9))
                .foregroundStyle(BrandTokens.Color.brass.opacity(0.8))
                .offset(x: -48, y: -22)
            Image(systemName: "sparkle")
                .font(.system(size: 11))
                .foregroundStyle(BrandTokens.Color.parchment.opacity(0.7))
                .offset(x: 36, y: 46)
        }
    }
}

/// Horizontal strip of partner / SDG logos (h_da · Geopark · SDG 4, 11, 15).
/// Renders only logos whose assets actually exist in the catalog.
struct PartnerLogoBar: View {
    var logoHeight: CGFloat = 48
    var sdgSize: CGFloat = 40
    var opacity: Double = 1.0
    /// All logos (partner + SDG) in one HStack instead of two stacked rows.
    var singleRow: Bool = false

    private var partnerNames: [String] {
        ["hda-logo", "geopark-logo"].filter { UIImage(named: $0) != nil }
    }
    private var sdgNames: [String] {
        ["sdg-04", "sdg-11", "sdg-15"].filter { UIImage(named: $0) != nil }
    }

    var body: some View {
        Group {
            if singleRow {
                HStack(spacing: BrandTokens.Space.s3) {
                    ForEach(partnerNames, id: \.self) { name in
                        Image(name)
                            .resizable()
                            .renderingMode(name == "hda-logo" ? .template : .original)
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: 100, maxHeight: logoHeight)
                            .foregroundStyle(BrandTokens.Color.parchment.opacity(0.9))
                    }
                    ForEach(sdgNames, id: \.self) { name in
                        Image(name)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: sdgSize, height: sdgSize)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
            } else {
                // Two rows so wide partner logos never overflow the screen width.
                VStack(spacing: BrandTokens.Space.s3) {
                    if !partnerNames.isEmpty {
                        HStack(spacing: BrandTokens.Space.s5) {
                            ForEach(partnerNames, id: \.self) { name in
                                Image(name)
                                    .resizable()
                                    .renderingMode(name == "hda-logo" ? .template : .original)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: 150, maxHeight: logoHeight)
                                    .foregroundStyle(BrandTokens.Color.parchment.opacity(0.9))
                            }
                        }
                    }
                    if !sdgNames.isEmpty {
                        HStack(spacing: BrandTokens.Space.s3) {
                            ForEach(sdgNames, id: \.self) { name in
                                Image(name)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: sdgSize, height: sdgSize)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                        }
                        .opacity(0.9)
                    }
                }
            }
        }
        .opacity(opacity)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, BrandTokens.Space.s4)
    }
}
