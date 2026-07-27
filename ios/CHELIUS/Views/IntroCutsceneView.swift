import SwiftUI

struct IntroCutsceneView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @State private var step = 0

    private let lines = [
        "The Odenwald, 1888.",
        "A geologist, long forgotten,\nwandered alone among these stones.",
        "He left something behind.\nHelp him find it again.",
    ]

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            VStack {
                Spacer()
                if step < lines.count {
                    Text(lines[step])
                        .font(.system(.title2, design: .serif).italic())
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, BrandTokens.Space.s6)
                        .transition(.opacity)
                        .id(step)
                }
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
        .onTapGesture { advance() }
        .onAppear {
            speakCurrentLine()
            scheduleAutoAdvance()
        }
    }

    /// Chelius narrates the current card; falls back to silence if the clip
    /// is missing (auto-advance then uses the fixed delay).
    private func speakCurrentLine() {
        SoundEngine.shared.playVoice("voice-intro-\(step + 1)", volume: 1.0)
    }

    /// Advances when the narration finishes (plus a beat); a tap skips ahead.
    private func scheduleAutoAdvance() {
        let currentStep = step
        let delay = (SoundEngine.shared.duration(of: "voice-intro-\(step + 1)") ?? 2.9) + 0.6
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard step == currentStep else { return }   // user already tapped
            advance()
        }
    }

    private func advance() {
        if step < lines.count - 1 {
            withAnimation(BrandTokens.Motion.standard) { step += 1 }
            speakCurrentLine()
            scheduleAutoAdvance()
        } else {
            // Always start fresh from Chelius meeting when going through the full intro.
            // Resume-from-progress is handled by the triple-tap shortcut on OnboardingView.
            ProgressStore.shared.reset()
            coord.advance(to: .cheliusMeeting)
        }
    }
}
