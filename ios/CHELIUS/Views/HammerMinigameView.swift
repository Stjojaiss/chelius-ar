import SwiftUI

/// Combined stone minigame — hammer phase then lupe phase, all in one AR session.
/// The stone is placed once and stays in scene throughout both phases.
struct HammerMinigameView: View {

    var onCompleted: (() -> Void)?

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var arController = ARSceneController()
    @StateObject private var motionService = DeviceMotionService()

    @State private var flashOpacity: Double = 0
    @State private var dustBurst = 0
    @State private var sparkleBurst = 0
    @State private var inLupePhase        = false
    @State private var crystalsDiscovered = false
    @State private var lupeManualZoom: Double = 0.0
    @State private var showMotionHint = false
    @State private var hintSwing      = false    // drives the swing animation
    @State private var crystalsFoundCount = 0
    @State private var crystalsTotalCount = 0
    @State private var hasAdvancedPastDiscovery = false

    private let maxHits = 5

    var body: some View {
        ZStack {
            // AR scene — single session for both phases.
            // During the lupe phase the whole AR view is digitally magnified
            // (RealityKit has no adjustable camera FOV) — camera feed and
            // virtual stone zoom together, like looking through a real loupe.
            ARExperienceView(mode: .hammerMinigame, controller: arController)
                .ignoresSafeArea()
                .scaleEffect(inLupePhase ? 1.0 + lupeManualZoom * 3.5 : 1.0,
                             anchor: .center)
                .animation(.easeInOut(duration: 0.15), value: lupeManualZoom)
                .clipped()
                .ignoresSafeArea()

            // Impact flash
            BrandTokens.Color.magma.opacity(flashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // ── Phase: placement ──────────────────────────────────────────
            if !arController.hasFoundTarget {
                placementHint
            }

            // ── Phase: hammer ─────────────────────────────────────────────
            if arController.hasFoundTarget && !arController.stoneIsCracked && !inLupePhase {
                hammerHUD
            }

            // Motion hint — shown for 4 s after stone is placed (first hammer phase)
            if showMotionHint && !inLupePhase {
                motionHintOverlay
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(5)
            }

            // Cracked — show "use lupe" prompt
            if arController.stoneIsCracked && !inLupePhase {
                crackedOverlay
                    .transition(.opacity)
            }

            // ── Phase: lupe ───────────────────────────────────────────────
            if inLupePhase && !crystalsDiscovered {
                lupePhaseUI
            }

            // Crystal discovery overlay
            if crystalsDiscovered {
                discoveryOverlay
                    .transition(.opacity)
                    .onAppear {
                        // Chelius congratulates once the shimmer has faded in
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                            SoundEngine.shared.playVoice("voice-congrats", volume: 1.0)
                        }
                    }
            }
        }
        .overlay(alignment: .topTrailing) {
            // Dev escape: settings / reset access from mid-experience
            BrassIconButton(systemImage: "gearshape.fill", label: "Settings") {
                coordinator.advance(to: .settings)
            }
            .padding(BrandTokens.Space.s4)
        }
        // Toolkit HUD — visible during hammer and lupe phases
        .overlay(alignment: .trailing) {
            if !crystalsDiscovered {
                ToolkitHUDView()
                    .padding(.trailing, BrandTokens.Space.s3)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: arController.stoneIsCracked)
        .animation(.easeInOut(duration: 0.3), value: arController.hasFoundTarget)
        .animation(.easeInOut(duration: 0.4), value: inLupePhase)
        .animation(.easeInOut(duration: 0.5), value: crystalsDiscovered)
        // Overlay VFX (RealityKit particles are iOS 18+): dust puff per
        // hammer blow, sparkle burst when the crystals reveal.
        .overlay(ParticleBurstView(preset: .dust, trigger: dustBurst))
        .overlay(ParticleBurstView(preset: .sparkle, trigger: sparkleBurst,
                                   origin: .init(x: 0.5, y: 0.5)))
        .preferredColorScheme(.dark)
        .onAppear {
            motionService.start()
            StoneEntityBuilder.onCrystalFound = { found, total in
                crystalsFoundCount = found
                crystalsTotalCount = total
                // Finding every crystal now drives completion directly —
                // the old "hold zoom at threshold for 3s" system fought
                // the aim-gated reveal (you'd have to hold dead-still
                // aimed at empty rock at max zoom) and could leave people
                // stuck unable to advance. A couple seconds after the
                // last one is found, move on automatically.
                if found >= total, total > 0 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        triggerCrystalDiscovery()
                    }
                }
            }
            arController.onLupeDiscovery = { triggerCrystalDiscovery() }
        }
        .onDisappear { motionService.stop() }
        .onChange(of: motionService.hitCount) { _, _ in
            guard arController.hasFoundTarget && !arController.stoneIsCracked && !inLupePhase else { return }
            arController.registerHammerHit()
            HapticEngine.hammerStrike()
            SoundEngine.shared.play("pickaxe", volume: 0.85)
            dustBurst += 1
            withAnimation(.easeOut(duration: 0.08)) { flashOpacity = 0.35 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeIn(duration: 0.25)) { flashOpacity = 0 }
            }
        }
        .onChange(of: arController.stoneIsCracked) { _, cracked in
            if cracked {
                HapticEngine.stoneCrack()
                SoundEngine.shared.play("stone-crack", volume: 1.0)
                dustBurst += 1   // big moment gets its own puff on top of the hit's
                // Chelius explains what to look for on the fresh surfaces
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    SoundEngine.shared.playVoice("voice-lupe-intro", volume: 1.0)
                }
                ProgressStore.shared.addNotebookEntry(
                    id: "note-stone-cracked",
                    title: "Stone Cracked Open",
                    body: "Five mighty hammer blows, and the melaquartz diorite finally gave way. Pale inclusions now shimmer within."
                )
            }
        }
        .onChange(of: lupeManualZoom) { _, zoom in
            arController.setManualLupeZoom(zoom)
        }
        .onChange(of: arController.hasFoundTarget) { _, placed in
            guard placed else { return }
            SoundEngine.shared.play("ar-place", volume: 0.8)
            // Chelius explains WHY we strike the stone (fresh fracture)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                SoundEngine.shared.playVoice("voice-hammer-intro", volume: 1.0)
            }
            // Show motion hint for 4 s when stone first appears
            withAnimation(BrandTokens.Motion.standard) { showMotionHint = true }
            hintSwing = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
                withAnimation(BrandTokens.Motion.standard) { showMotionHint = false }
            }
        }
        .onChange(of: arController.hammerHitCount) { _, count in
            // Dismiss hint as soon as user starts swinging
            if count > 0 { withAnimation(BrandTokens.Motion.fast) { showMotionHint = false } }
        }
    }

    // MARK: - Hammer Phase

    private var placementHint: some View {
        VStack {
            Spacer()
            ParchmentCard {
                VStack(spacing: BrandTokens.Space.s2) {
                    Image(systemName: "hammer.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(BrandTokens.Color.brass)
                    Text("Place the stone on a flat surface\nto begin hammering.")
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(BrandTokens.Color.sediment)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, BrandTokens.Space.s5)
            .padding(.bottom, BrandTokens.Space.s8)
        }
        .transition(.opacity)
    }

    private var hammerHUD: some View {
        VStack {
            VStack(spacing: BrandTokens.Space.s2) {
                Text("Swing your phone like a hammer!")
                    .font(.system(.callout, design: .serif).italic())
                    .foregroundStyle(BrandTokens.Color.parchment.opacity(0.8))
                    .multilineTextAlignment(.center)
                HammerHUDView(
                    hitCount: arController.hammerHitCount,
                    maxHits: maxHits,
                    swingIntensity: motionService.swingIntensity
                )
            }
            .padding(.horizontal, BrandTokens.Space.s5)
            .padding(.top, BrandTokens.Space.s9)
            Spacer()
        }
        .transition(.opacity)
    }

    private var crackedOverlay: some View {
        ZStack {
            BrandTokens.Color.magma.opacity(0.18).ignoresSafeArea()
            VStack(spacing: BrandTokens.Space.s5) {
                Spacer()
                ParchmentCard {
                    VStack(spacing: BrandTokens.Space.s3) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(BrandTokens.Color.magma)
                        Text("Stone cracked open!")
                            .font(.system(.title2, design: .serif))
                            .foregroundStyle(BrandTokens.Color.sediment)
                        Text("First fresh surface in 340 million years.")
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.7))
                            .multilineTextAlignment(.center)
                        HStack(spacing: BrandTokens.Space.s5) {
                            VStack(spacing: BrandTokens.Space.s2) {
                                ZStack {
                                    Circle().fill(BrandTokens.Color.brass.opacity(0.12))
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(BrandTokens.Color.brass)
                                }
                                .frame(width: 44, height: 44)
                                Text("True colors")
                                    .font(BrandTokens.Typeface.caption)
                                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.75))
                            }
                            VStack(spacing: BrandTokens.Space.s2) {
                                ZStack {
                                    Circle().fill(BrandTokens.Color.brass.opacity(0.12))
                                    Image(systemName: "plus.magnifyingglass")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(BrandTokens.Color.brass)
                                }
                                .frame(width: 44, height: 44)
                                Text("Look closer")
                                    .font(BrandTokens.Typeface.caption)
                                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.75))
                            }
                        }
                        .padding(.top, 2)
                    }
                }
                .padding(.horizontal, BrandTokens.Space.s6)

                BrassButton(title: "Use Magnifying Glass") {
                    // Switch mode on the SAME controller — stone stays in place
                    ProgressStore.shared.update { $0.currentPhase = .lupeMinigame }
                    arController.switchToLupeMode()
                    withAnimation(BrandTokens.Motion.standard) { inLupePhase = true }
                }
                .padding(.horizontal, BrandTokens.Space.s6)
                .padding(.bottom, BrandTokens.Space.s8)
            }
        }
    }

    // MARK: - Motion Hint

    /// Brief animated overlay explaining the swing gesture, auto-dismissed after 4.5 s
    /// or on first hammer hit.
    private var motionHintOverlay: some View {
        VStack {
            Spacer()
            ParchmentCard {
                VStack(spacing: BrandTokens.Space.s3) {
                    Image(systemName: "hammer.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(BrandTokens.Color.brass)
                        .rotationEffect(.degrees(hintSwing ? 24 : -24), anchor: .topTrailing)
                        .animation(
                            .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                            value: hintSwing
                        )

                    // Plain, direct instruction — the old animated diagram
                    // (ghost phone icon + arrow + stone target) read as
                    // confusing/"sideways" rather than clear.
                    Text("Hold your phone and swing it like a hammer")
                        .font(.system(.title3, design: .serif).weight(.bold))
                        .foregroundStyle(BrandTokens.Color.sediment)
                        .multilineTextAlignment(.center)

                    Text("Tap to dismiss")
                        .font(.system(size: 16))
                        .foregroundStyle(BrandTokens.Color.sediment.opacity(0.35))
                }
                .padding(.vertical, BrandTokens.Space.s2)
            }
            .padding(.horizontal, BrandTokens.Space.s6)
            .onTapGesture {
                withAnimation(BrandTokens.Motion.fast) { showMotionHint = false }
            }
            .padding(.bottom, BrandTokens.Space.s9)
        }
    }

    private func triggerCrystalDiscovery() {
        guard !crystalsDiscovered else { return }
        withAnimation { crystalsDiscovered = true }
        HapticEngine.crystalShimmer()
        SoundEngine.shared.play("crystal-shimmer", volume: 1.0)
        sparkleBurst += 1
        arController.resetCameraFOV()
        // AR congratulation: Chelius steps up beside the stone and
        // delivers his praise in person (voice-congrats follows).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            arController.spawnCheliusCompanion()
        }
        // Don't leave people stuck on this screen waiting to tap Continue —
        // move on to field collection automatically 10s after all crystals
        // are found. The button stays as a manual skip-ahead.
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
            advancePastDiscovery()
        }
    }

    private func advancePastDiscovery() {
        guard !hasAdvancedPastDiscovery else { return }
        hasAdvancedPastDiscovery = true
        ProgressStore.shared.completeMinigame(
            "lupe-melaquarzdiorit",
            title: "Crystals Discovered",
            body: "You observed the crystal inclusions in the melaquartz diorite through the magnifying glass."
        )
        onCompleted?()
    }

    // MARK: - Lupe Phase

    @ViewBuilder
    private var lupePhaseUI: some View {
        // Fixed lens overlay — lens stays centered, user moves phone to look through it
        LupeOverlayView(zoomLevel: lupeManualZoom)
            .transition(.opacity)

        // Horizontal zoom slider at the bottom — easy thumb reach
        VStack {
            Spacer()
            HorizontalLupeSlider(value: $lupeManualZoom)
                .padding(.bottom, BrandTokens.Space.s8)
        }

        // Instruction hint at top
        VStack {
            HStack(spacing: BrandTokens.Space.s2) {
                Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                    .font(.title3)
                    .foregroundStyle(BrandTokens.Color.brass)
                Text("Move your phone to look around · Slide to zoom in")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.parchment)
            }
            .padding(BrandTokens.Space.s3)
            .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.85)))
            .padding(.top, BrandTokens.Space.s9)

            // Found-count readout — the sparkle burst alone was easy to
            // miss while aiming the loupe, so it wasn't clear a crystal had
            // actually registered.
            if crystalsTotalCount > 0 {
                HStack(spacing: BrandTokens.Space.s2) {
                    Image(systemName: "hexagon.fill")
                        .font(.caption)
                        .foregroundStyle(BrandTokens.Color.brass)
                    Text("\(crystalsFoundCount) / \(crystalsTotalCount) crystals found")
                        .font(BrandTokens.Typeface.caption.weight(.semibold))
                        .foregroundStyle(BrandTokens.Color.parchment)
                }
                .padding(.horizontal, BrandTokens.Space.s4)
                .padding(.vertical, BrandTokens.Space.s2)
                .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.85)))
                .padding(.top, BrandTokens.Space.s3)
                .animation(BrandTokens.Motion.standard, value: crystalsFoundCount)
            }
            Spacer()
        }
    }

    // MARK: - Discovery Overlay

    private var discoveryOverlay: some View {
        ZStack {
            BrandTokens.Color.sediment.opacity(0.7).ignoresSafeArea()
            VStack(spacing: BrandTokens.Space.s5) {
                Spacer()
                ParchmentCard {
                    VStack(spacing: BrandTokens.Space.s3) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 48))
                            .foregroundStyle(BrandTokens.Color.brass)
                        Text("Crystals discovered!")
                            .font(.system(.title2, design: .serif))
                            .foregroundStyle(BrandTokens.Color.sediment)
                        Text("The inclusions in the melaquartz diorite sparkle in the lens's light.")
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.7))
                            .multilineTextAlignment(.center)

                        BrassDivider()

                        Text("\u{201C}Magnificent! Light feldspar, glassy quartz — and those dark needles are hornblende. You have a geologist's eye, my friend!\u{201D}\n— Karl Chelius")
                            .font(BrandTokens.Typeface.caption.italic())
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, BrandTokens.Space.s6)

                BrassButton(title: "Continue") {
                    advancePastDiscovery()
                }
                .padding(.horizontal, BrandTokens.Space.s6)
                .padding(.bottom, BrandTokens.Space.s8)
            }
        }
    }
}
