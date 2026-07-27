import SwiftUI
import CoreLocation

/// AR view where the user meets Karl Chelius.
/// Places the avatar on a detected surface, plays auto-narration bubbles,
/// then gifts the Notizbuch and advances the flow.
struct CheliusMeetingView: View {

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var arController = ARSceneController()
    /// Location service used only to record the start GPS once Chelius is placed.
    @StateObject private var locationService = LocationService()

    private let narrationLines: [DialogueLine] = [
        DialogueLine(id: "n1", phase: "cheliusMeeting",
                     text: "Ah, at last! I am Karl Chelius — geologist, cartographer, explorer of the Odenwald.",
                     durationHint: 10.5),  // slower new voice runs 9.8s
        DialogueLine(id: "n2", phase: "cheliusMeeting",
                     text: "I got a bit too drunk and lost my tools — my hammer and my magnifying glass, somewhere among these rocks!",
                     durationHint: 10.0),  // regenerated voice-meeting-2, runs 9.44s
        DialogueLine(id: "n3", phase: "cheliusMeeting",
                     text: "Without my tools I cannot continue my research. Would you help me? Take this field notebook — every discovery must be written down.",
                     durationHint: 14.0)   // 13.4s
    ]

    @State private var lineIndex = 0
    @State private var showNotebookGift = false
    @State private var arrowVisible = true
    /// True once the Wake_Up animation has finished and dialogue can begin
    @State private var wakeUpDone = false
    @State private var appearBurst = 0

    // Animation clip names per dialogue line (Wake_Up plays BEFORE dialogue starts).
    // Drunk_Idle was misassigned to lines 0/2 (calm greeting/asking-for-help)
    // while line 1 is the one that actually says "I got a bit too drunk" —
    // moved it there so the animation matches what he's saying. The
    // "energetic" talk clips (raised hands, big gestures) still read as too
    // hectic for an old, tired geologist, so the calm lines keep quiet clips.
    private let lineAnimations = [
        "Meshy_AI_Animation_Breathing_Idle",               // line 0 — greets the player, calm
        "Meshy_AI_Animation_Drunk_Idle",                    // line 1 — "I got a bit too drunk…" — matches the clip
        "Meshy_AI_Animation_Looking_Down",                  // line 2 — asking for help, calm searching glance
    ]

    var body: some View {
        ZStack {
            ARExperienceView(mode: .cheliusMeeting, controller: arController)
                .ignoresSafeArea()

            // ── Top controls ─────────────────────────────────────────────
            VStack {
                HStack {
                    // Back → permissions (entry point, no separate onboarding screen anymore)
                    BrassIconButton(systemImage: "chevron.left", label: "Back") {
                        coordinator.advance(to: .permissions)
                    }
                    .padding(.leading, BrandTokens.Space.s4)

                    Spacer()

                    // Replay dialogue from start
                    if wakeUpDone && !showNotebookGift {
                        BrassIconButton(systemImage: "arrow.counterclockwise",
                                        label: "Replay dialogue") {
                            SoundEngine.shared.stopVoices()
                            lineIndex = 0
                            arController.transitionCheliusAnimation(to: lineAnimations[0], loop: true)
                            SoundEngine.shared.playVoice("voice-meeting-1", volume: 1.0)
                        }
                        .padding(.trailing, BrandTokens.Space.s3)
                    }

                    // Settings
                    BrassIconButton(systemImage: "gearshape.fill", label: "Settings") {
                        coordinator.advance(to: .settings)
                    }
                    .padding(.trailing, BrandTokens.Space.s4)
                }
                .padding(.top, BrandTokens.Space.s4)
                Spacer()
            }
            .zIndex(10)

            // Tap hint (before placement)
            if !arController.hasFoundTarget {
                VStack {
                    Spacer()
                    VStack(spacing: BrandTokens.Space.s2) {
                        Image(systemName: "viewfinder")
                            .font(.system(size: 36))
                            .foregroundStyle(BrandTokens.Color.brass)
                        Text("Find an open space —\nChelius will appear")
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.parchment)
                            .multilineTextAlignment(.center)
                    }
                    .padding(BrandTokens.Space.s4)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(BrandTokens.Color.sediment.opacity(0.65))
                    )
                    .opacity(arrowVisible ? 1 : 0.3)
                    .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                               value: arrowVisible)
                    .padding(.bottom, BrandTokens.Space.s8)
                }
            }

            // Dialogue bubble — only shown after Wake_Up has finished
            if wakeUpDone && lineIndex < narrationLines.count {
                VStack {
                    Spacer()
                    DialogueBubbleView(
                        text: narrationLines[lineIndex].text,
                        // Read the real audio length so the bubble never
                        // out-races the voice line again if it's ever
                        // regenerated at a different pace — hardcoded hints
                        // drifted out of sync with the slower new TTS and
                        // cut Chelius off mid-sentence.
                        duration: (SoundEngine.shared.duration(of: "voice-meeting-\(lineIndex + 1)")
                                   ?? narrationLines[lineIndex].durationHint) + 0.6
                    ) {
                        lineIndex += 1
                        if lineIndex >= narrationLines.count {
                            // Bow animation before showing notebook gift
                            arController.transitionCheliusAnimation(
                                to: "Meshy_AI_Animation_Formal_Bow", loop: false
                            )
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                withAnimation { showNotebookGift = true }
                            }
                        }
                    }
                    // id() forces SwiftUI to recreate the view for each new line,
                    // which re-fires onAppear and restarts the auto-advance timer.
                    .id(lineIndex)
                    .transition(.opacity)
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s7)
                }
                .transition(.opacity)
            }

            // Notebook gift overlay
            if showNotebookGift {
                notebookGiftOverlay
            }
        }
        .onAppear {
            arrowVisible = true
            locationService.requestAuthorization()
            locationService.start()
        }
        .onDisappear {
            locationService.stop()
        }
        // When Chelius is placed he is found asleep on the ground.
        // Wake-up chain: sleep → toss and turn → wake up → look around
        // dumbfounded → stand up → dialogue begins.
        .overlay(ParticleBurstView(preset: .goldenMotes, trigger: appearBurst,
                                   origin: .init(x: 0.5, y: 0.6)))
        .onChange(of: arController.hasFoundTarget) { _, placed in
            guard placed else { return }
            HapticEngine.cheliusAppear()
            appearBurst += 1
            SoundEngine.shared.play("chelius-appear", volume: 0.9)
            // Record the user's start location so WalkingView works from here
            if let coord = locationService.location?.coordinate {
                coordinator.anchorMarkersToStartLocation(coord)
            }
            // Wake-up, simplified per direction: he is placed lying (Sleep),
            // then stands up ONCE, then enters the talking idle. The side-lying
            // / toss / look-around clips were removed — they read as chaos.
            playWakeChain([
                "Meshy_AI_Animation_Stand_Up3",
            ], index: 0, startDelay: 1.2)
        }
        // Each subsequent dialogue line triggers its own animation + voice line
        .onChange(of: lineIndex) { _, idx in
            guard idx > 0, idx < lineAnimations.count else { return }
            arController.transitionCheliusAnimation(to: lineAnimations[idx])
            SoundEngine.shared.playVoice("voice-meeting-\(idx + 1)", volume: 1.0)
        }
    }

    private func acceptNotebookGift() {
        ProgressStore.shared.collectTool(
            Tool(id: "notizbuch", kind: .notizbuch,
                 name: "Field Notebook", shortDescription: "Karl Chelius's field notebook",
                 markerID: nil, isCollected: true)
        )
        ProgressStore.shared.update { $0.currentPhase = .hammerFound }
    }

    /// Plays the wake-up transitions in order, each starting exactly when the
    /// previous clip finishes (`transitionCheliusAnimation` returns its measured
    /// length). When the chain ends, Chelius enters the talking idle and the
    /// first dialogue line unlocks.
    private func playWakeChain(_ clips: [String], index: Int, startDelay: Double) {
        guard index < clips.count else {
            DispatchQueue.main.asyncAfter(deadline: .now() + startDelay) {
                arController.transitionCheliusAnimation(to: lineAnimations[0], loop: true)
                withAnimation(BrandTokens.Motion.standard) { wakeUpDone = true }
                // Small beat after standing up before he starts talking —
                // going straight from "finished standing" to "speaking" felt
                // rushed.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    SoundEngine.shared.playVoice("voice-meeting-1", volume: 1.0)
                }
            }
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + startDelay) {
            let dur = arController.transitionCheliusAnimation(to: clips[index], loop: false)
            // Chain the next clip to this one's real end (clamped for safety).
            // Standing Up alone runs ~11.4s (343 frames @ 30fps) — the old 6s
            // cap cut it off mid-motion, snapping Chelius straight to the
            // talking idle instead of finishing the stand-up.
            let hold = min(15.0, max(0.8, dur - 0.1))
            playWakeChain(clips, index: index + 1, startDelay: hold)
        }
    }

    private var notebookGiftOverlay: some View {
        ZStack {
            // Chelius stays visible in AR behind the card — no full-screen cut.
            VStack {
                // "Received!" badge floating near the top
                HStack(spacing: BrandTokens.Space.s2) {
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(BrandTokens.Color.brass)
                    Text("Received!")
                        .font(BrandTokens.Typeface.heading.weight(.bold))
                        .tracking(2)
                        .textCase(.uppercase)
                        .foregroundStyle(BrandTokens.Color.brass)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.vertical, BrandTokens.Space.s3)
                .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.85)))
                .padding(.top, BrandTokens.Space.s9)

                Spacer()

                VStack(spacing: BrandTokens.Space.s4) {
                    Text("Field Notebook")
                        .font(.system(.title, design: .serif).bold())
                        .foregroundStyle(BrandTokens.Color.sediment)

                    Text("\u{201C}No discovery is worth anything unless it is written down.\u{201D}\n— Karl Chelius")
                        .font(.system(.callout, design: .serif).italic())
                        .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    // Primary: open notebook to browse entries before starting
                    // the search. IMPORTANT: advance the phase FIRST, otherwise
                    // "resume journey" from the notebook replays this meeting.
                    BrassButton(title: "Open Field Notebook", systemImage: "book.closed.fill") {
                        acceptNotebookGift()
                        coordinator.advance(to: .notebook)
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
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .onAppear {
            SoundEngine.shared.play("collect", volume: 0.9)
        }
    }
}
