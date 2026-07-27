import SwiftUI

struct BelongingCardView: View {
    @EnvironmentObject private var coord: AppCoordinator

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: BrandTokens.Space.s7)

                // The collected stone as a slowly rotating 3-D model — the hero
                // of this screen. Camera control lets the user turn it by hand.
                StoneSceneView(artifactKind: .prizedStone)
                    .frame(height: UIScreen.main.bounds.height * 0.38)
                    .padding(.horizontal, BrandTokens.Space.s5)

                VStack(spacing: BrandTokens.Space.s4) {
                    HStack(spacing: BrandTokens.Space.s2) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(BrandTokens.Color.brass)
                        Text("Your Find")
                            .font(BrandTokens.Typeface.caption.weight(.semibold))
                            .tracking(2)
                            .textCase(.uppercase)
                            .foregroundStyle(BrandTokens.Color.brass)
                    }

                    Text("\(coord.currentArtifact?.name ?? "The Melaquartz Diorite")\nis now part of your story.")
                        .font(.system(.title2, design: .serif).italic())
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .multilineTextAlignment(.center)

                    Text("Your discovery joins your field collection — the boulder stays where it belongs.")
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.parchment.opacity(0.6))
                        .multilineTextAlignment(.center)

                    Text("Rotate the stone with your finger")
                        .font(.system(size: 16))
                        .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.7))
                        .padding(.top, BrandTokens.Space.s2)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.top, BrandTokens.Space.s5)

                Spacer()

                BrassButton(title: "Read Chelius' Notes", systemImage: "book.pages") {
                    coord.advance(to: .outro)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.bottom, BrandTokens.Space.s7)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            SoundEngine.shared.play("crystal-shimmer", volume: 0.7)
            HapticEngine.notification(.success)
            // Chelius closes the emotional beat once the shimmer settles.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                SoundEngine.shared.playVoice("voice-belonging", volume: 1.0)
            }
        }
        .onDisappear { SoundEngine.shared.stopVoices() }
    }
}
