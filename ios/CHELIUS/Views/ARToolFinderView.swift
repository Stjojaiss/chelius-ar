import SwiftUI

/// AR view where the user finds a physical tool (Hammer or Lupe).
/// The tool appears automatically on a detected surface.
/// After collecting it, a full-screen splash shows the 3D model with Chelius's quote.
/// Karl Chelius also appears as a 3D avatar near the tool.
struct ARToolFinderView: View {

    let toolKind: ToolKind
    var onCollected: (() -> Void)?

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var arController = ARSceneController()
    @State private var showPickUp  = false
    @State private var collected   = false
    @State private var collectBurst = 0
    @State private var hasAdvanced = false

    private func collectTool() {
        HapticEngine.collect()
        SoundEngine.shared.play("collect", volume: 1.0)
        collectBurst += 1
        withAnimation(BrandTokens.Motion.standard) { collected = true }
        // Chelius speaks his quote about the tool while the card shows it.
        let quoteKey = toolKind == .hammer ? "voice-quote-hammer" : "voice-quote-lupe"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            SoundEngine.shared.playVoice(quoteKey, volume: 1.0)
        }
        // With the lupe (the second/last tool) collected, both tools are
        // found — carry the player straight into the map-reveal scene
        // instead of stranding them on a "Continue" tap. The hammer still
        // needs a tap since it only leads to the lupe search next.
        //
        // Wait out the quote before leaving: it runs 13.6 s for the lupe, so
        // the old fixed 10 s cut Chelius off two thirds of the way through
        // his own line and then changed screens on top of him.
        if toolKind == .lupe {
            let quoteLength = SoundEngine.shared.duration(of: quoteKey) ?? 9.2
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8 + quoteLength + 1.0) {
                advance()
            }
        }
    }

    private func advance() {
        guard !hasAdvanced else { return }
        hasAdvanced = true
        onCollected?()
    }

    var body: some View {
        ZStack {
            ARExperienceView(mode: .toolFinder(toolKind), controller: arController)
                .ignoresSafeArea()

            // Search hint (before tool auto-places)
            if !arController.hasFoundTarget {
                VStack {
                    Spacer()
                    ParchmentCard {
                        VStack(spacing: BrandTokens.Space.s2) {
                            Image(systemName: toolIcon)
                                .font(.system(size: 32))
                                .foregroundStyle(BrandTokens.Color.brass)
                            Text(searchHint)
                                .font(.system(.callout, design: .serif))
                                .foregroundStyle(BrandTokens.Color.sediment)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s8)
                }
            }

            // Pick-up button — appears 1.5 s after tool lands (fallback for users who miss the tap)
            if showPickUp && !collected {
                VStack {
                    Spacer()
                    BrassButton(title: "Pick up \(toolName)", systemImage: toolIcon) {
                        // Same beat as tapping the 3D model: Chelius steps in
                        // first, then the collect moment fires.
                        arController.spawnCheliusCompanion()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            collectTool()
                        }
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s7)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            // Full-screen collection splash
            if collected {
                collectedSplash
                    .transition(.opacity)
            }
        }
        .overlay(alignment: .topTrailing) {
            if !collected {
                BrassIconButton(systemImage: "gearshape.fill", label: "Settings") {
                    coordinator.advance(to: .settings)
                }
                .padding(BrandTokens.Space.s4)
            }
        }
        // Toolkit HUD on the right side — visible while looking for the tool
        .overlay(alignment: .trailing) {
            if arController.hasFoundTarget && !collected {
                ToolkitHUDView()
                    .padding(.trailing, BrandTokens.Space.s3)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .overlay(ParticleBurstView(preset: .sparkle, trigger: collectBurst,
                                   origin: .init(x: 0.5, y: 0.55)))
        .animation(BrandTokens.Motion.standard, value: collected)
        .animation(BrandTokens.Motion.standard, value: showPickUp)
        .onAppear {
            // Tap the 3D model directly to pick it up.
            // Chelius appears immediately after the tap, before the splash.
            arController.onToolNodeTapped = {
                arController.spawnCheliusCompanion()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    collectTool()
                }
            }
        }
        .onChange(of: arController.hasFoundTarget) { _, found in
            guard found else { return }
            HapticEngine.impact(.medium)
            SoundEngine.shared.play("tool-found", volume: 0.9)
            // Pick-up button appears 1.5 s after tool lands as a fallback
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(BrandTokens.Motion.standard) { showPickUp = true }
            }
        }
    }

    // MARK: - Collected Card (stays in AR)

    /// Bottom sheet over the live AR view — the real tool and Chelius stay
    /// visible behind it instead of cutting to a full-screen splash.
    private var collectedSplash: some View {
        VStack {
            // "Found!" badge floating near the top
            HStack(spacing: BrandTokens.Space.s2) {
                Image(systemName: toolIcon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(BrandTokens.Color.brass)
                Text("Found!")
                    .font(BrandTokens.Typeface.heading.weight(.bold))
                    .tracking(2.5)
                    .textCase(.uppercase)
                    .foregroundStyle(BrandTokens.Color.brass)
            }
            .padding(.horizontal, BrandTokens.Space.s5)
            .padding(.vertical, BrandTokens.Space.s3)
            .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.85)))
            .padding(.top, BrandTokens.Space.s9)

            Spacer()

            // Bottom card — quote + usage, AR keeps running behind it
            VStack(spacing: BrandTokens.Space.s4) {
                Text(toolName)
                    .font(.system(.title, design: .serif).bold())
                    .foregroundStyle(BrandTokens.Color.sediment)

                Text(toolQuote)
                    .font(.system(.callout, design: .serif).italic())
                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                // Why it matters, at a glance — pictograms instead of a
                // paragraph nobody reads. Short lead-in so the icons read
                // as "what this tool is for" instead of loose symbols.
                Text("WHAT IT'S FOR")
                    .font(.system(size: 15, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.5))

                HStack(spacing: BrandTokens.Space.s5) {
                    ForEach(toolPictograms, id: \.label) { p in
                        VStack(spacing: BrandTokens.Space.s2) {
                            ZStack {
                                Circle().fill(BrandTokens.Color.brass.opacity(0.12))
                                Image(systemName: p.icon)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(BrandTokens.Color.brass)
                            }
                            .frame(width: 52, height: 52)
                            Text(p.label)
                                .font(BrandTokens.Typeface.caption.weight(.medium))
                                .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                        }
                    }
                }

                BrassButton(title: "Got it · Continue") {
                    advance()
                }
            }
            .padding(BrandTokens.Space.s5)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(BrandTokens.Color.parchment)
                    .shadow(color: .black.opacity(0.35), radius: 18, y: -4)
            )
            .padding(.horizontal, BrandTokens.Space.s4)
            .padding(.bottom, BrandTokens.Space.s4)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Tool Strings

    private var toolIcon: String {
        switch toolKind {
        case .hammer:    return "hammer.fill"
        case .lupe:      return "magnifyingglass.circle.fill"
        case .notizbuch: return "book.closed.fill"
        }
    }

    private var toolName: String {
        switch toolKind {
        case .hammer:    return "Geologist's Hammer"
        case .lupe:      return "Magnifying Glass"
        case .notizbuch: return "Field Notebook"
        }
    }

    private var searchHint: String {
        switch toolKind {
        case .hammer:    return "Find the hammer.\nPoint your camera at a flat surface …"
        case .lupe:      return "Find the magnifying glass.\nPoint your camera at a flat surface …"
        case .notizbuch: return "Point your camera at a flat surface."
        }
    }

    private var toolQuote: String {
        switch toolKind {
        case .hammer:
            return "\u{201C}A geologist without a hammer is like a cartographer without a pen — he can observe, but never prove.\u{201D}\n— Karl Chelius, 1888"
        case .lupe:
            return "\u{201C}Only under the lens does stone show its true face. The naked eye sees surfaces — the loupe reveals entire worlds.\u{201D}\n— Karl Chelius, 1889"
        case .notizbuch:
            return "\u{201C}No discovery is worth anything unless it is written down.\u{201D}\n— Karl Chelius"
        }
    }

    /// Why-it-matters, as icon + one word — replaces the old paragraph.
    private var toolPictograms: [(icon: String, label: String)] {
        switch toolKind {
        case .hammer:
            return [("hammer.fill", "Break open"),
                    ("sparkles", "Fresh surface"),
                    ("eye.fill", "See inside")]
        case .lupe:
            return [("plus.magnifyingglass", "10× zoom"),
                    ("hexagon.fill", "Crystals"),
                    ("clock.arrow.circlepath", "Rock history")]
        case .notizbuch:
            return [("mappin.circle.fill", "Site"),
                    ("square.and.pencil", "Notes"),
                    ("checkmark.seal.fill", "Proof")]
        }
    }
}
