import AVFoundation
import SwiftUI

/// Curiosity outro per ADR 0002.
///
/// Primary: parchment prompt asking whether the walker wants to read
/// what Chelius wrote about the prized stone.
/// On accept: diary page image + one-paragraph Odenwald geology context.
/// Secondary: share-card tap, demoted below the primary prompt.
struct OutroView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @State private var phase: Phase = .prompt

    private enum Phase { case prompt, diaryPage }

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()	     
            switch phase {
            case .prompt: promptView
            case .diaryPage: diaryPageView
            }
        }
        .preferredColorScheme(.dark)
        .transition(.opacity)
        .animation(BrandTokens.Motion.standard, value: phase)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                SoundEngine.shared.playVoice("voice-outro-prompt", volume: 1.0)
            }
        }
        .onDisappear { SoundEngine.shared.stopVoices() }
    }

    // MARK: - Prompt

    private var promptView: some View {
        VStack(spacing: 0) {
            Spacer()

            // Chelius's field notebook, slowly turning — the object this
            // final beat is about.
            ToolSceneView(toolKind: .notizbuch)
                .frame(height: UIScreen.main.bounds.height * 0.24)
                .padding(.bottom, BrandTokens.Space.s4)

            VStack(alignment: .leading, spacing: BrandTokens.Space.s5) {
                Text("Would you like to read what I wrote about this stone?")
                    .font(.system(.title2, design: .serif).italic())
                    .foregroundStyle(BrandTokens.Color.parchment)
                    .multilineTextAlignment(.leading)

                BrassButton(title: "Read Diary Entry", systemImage: "book.pages") {
                    withAnimation(BrandTokens.Motion.standard) { phase = .diaryPage }
                }

                BrassButton(title: "Continue to Collection", systemImage: "chevron.right",
                           prominence: .secondary) {
                    coord.enterGallery()
                }
                .padding(.top, BrandTokens.Space.s2)
            }
            .padding(BrandTokens.Space.s6)
            .background(
                RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                    .fill(BrandTokens.Color.sediment.opacity(0.85))
                    .overlay(
                        RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                            .stroke(BrandTokens.Color.brass.opacity(0.35), lineWidth: 1)
                    )
            )
            .padding(.horizontal, BrandTokens.Space.s5)

            Spacer()
        }
    }

    // MARK: - Diary page

    private var diaryPageView: some View {
        ScrollView {
            VStack(spacing: BrandTokens.Space.s6) {

                RibbonLabel(text: "Felsenmeer · July 25, 1888")
                    .padding(.top, BrandTokens.Space.s7)

                // Stand-in diary page image (replaced with real scan before publication).
                diaryPageImage

                // Odenwald geology context paragraph.
                if let paragraph = coord.outroContextParagraph {
                    VStack(alignment: .leading, spacing: BrandTokens.Space.s4) {
                        Text(paragraph)
                            .font(BrandTokens.Typeface.body)
                            .foregroundStyle(BrandTokens.Color.parchment)
                            .lineSpacing(4)

                        if coord.outroContextParagraphIsStandIn {
                            standInFooter
                        }
                    }
                    .padding(BrandTokens.Space.s5)
                    .background(
                        RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                            .fill(BrandTokens.Color.sediment.opacity(0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                                    .stroke(BrandTokens.Color.brass.opacity(0.25), lineWidth: 0.75)
                            )
                    )
                    .padding(.horizontal, BrandTokens.Space.s5)
                }

                BrassButton(title: "Open Field Collection", systemImage: "books.vertical") {
                    coord.enterGallery()
                }
                .padding(.horizontal, BrandTokens.Space.s5)

                Spacer().frame(height: BrandTokens.Space.s9)
            }
        }
    }

    @ViewBuilder
    private var diaryPageImage: some View {
        let imageName = "diary-final-stand-in"
        Group {
            if let uiImage = UIImage(named: imageName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: BrandTokens.Radius.md))
                    .overlay(
                        RoundedRectangle(cornerRadius: BrandTokens.Radius.md)
                            .stroke(BrandTokens.Color.brass.opacity(0.4), lineWidth: 1)
                    )
            } else {
                // No scan bundled yet — a live 3D turntable of the actual
                // specimen reads far more "this is a real find" than a wall
                // of italic prose, with a one-line caption instead of a
                // paragraph nobody reads front-to-back.
                ParchmentCard {
                    VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
                        Text("From the Field Notebook")
                            .font(BrandTokens.Typeface.caption.weight(.semibold))
                            .tracking(2)
                            .textCase(.uppercase)
                            .foregroundStyle(BrandTokens.Color.brass)

                        StoneSceneView(artifactKind: .prizedStone)
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: BrandTokens.Radius.md))
                            .overlay(
                                RoundedRectangle(cornerRadius: BrandTokens.Radius.md)
                                    .stroke(BrandTokens.Color.brass.opacity(0.3), lineWidth: 1)
                            )

                        Text("Quartz diorite. Feldspar, hornblende — 340 million years, cracked open today.")
                            .font(.system(.callout, design: .serif).italic())
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)

                        Text("— K. Chelius, summer 1888")
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.55))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
        }
        .padding(.horizontal, BrandTokens.Space.s5)
    }

    private var standInFooter: some View {
        Text("Sources will be verified before publication.")
            .font(BrandTokens.Typeface.caption)
            .foregroundStyle(BrandTokens.Color.graniteMist)
            .italic()
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
