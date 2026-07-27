import SwiftUI

/// AR field-study scene: Chelius's expedition table with the cracked stone,
/// his tools, and tappable mineral annotation pins. Entered from the
/// notebook's collection page after the stone has been discovered.
struct FieldStudyView: View {

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var arController = ARSceneController()

    private static let annotationTexts: [String: (title: String, body: String)] = [
        "feldspar": ("Feldspar",
            "The pale, blocky crystals. Plagioclase feldspar makes up most of this stone — under the loupe you can spot fine parallel striations on its cleavage faces, the twinning lines that give it away."),
        "quartz": ("Quartz",
            "The glassy, grey grains filling the spaces between the other minerals. Quartz has no cleavage planes of its own here — it simply froze into whatever room was left, 340 million years ago."),
        "hornblende": ("Hornblende",
            "The dark, needle-shaped crystals. Hornblende and biotite give the melaquartz diorite its unusually dark colour — that is the \u{201C}mela\u{201D} (Greek for black) in its name."),
        "tool-hammer": ("Geologist's Hammer",
            "\u{201C}A geologist without a hammer is like a cartographer without a pen — he can observe, but never prove.\u{201D} — Karl Chelius, 1888"),
        "tool-lupe": ("Magnifying Glass",
            "\u{201C}Only under the lens does stone show its true face. The naked eye sees surfaces — the loupe reveals entire worlds.\u{201D} — Karl Chelius, 1889"),
        "tool-notebook": ("Field Notebook",
            "\u{201C}No discovery is worth anything unless it is written down.\u{201D} — Karl Chelius"),
        "tool-winebottle": ("An Empty Bottle",
            "Tucked behind the notebook, half-hidden. Chelius has never once mentioned it — and you've decided not to ask."),
    ]

    var body: some View {
        ZStack {
            ARExperienceView(mode: .fieldStudy, controller: arController)
                .ignoresSafeArea()

            // Placement hint
            if !arController.hasFoundTarget {
                VStack {
                    Spacer()
                    ParchmentCard {
                        VStack(spacing: BrandTokens.Space.s2) {
                            Image(systemName: "table.furniture")
                                .font(.system(size: 30))
                                .foregroundStyle(BrandTokens.Color.brass)
                            Text("Point at the floor —\nChelius will set up his field table.")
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

            // Hint once placed
            if arController.hasFoundTarget && arController.selectedAnnotation == nil {
                VStack {
                    HStack(spacing: BrandTokens.Space.s2) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(BrandTokens.Color.brass)
                        Text("Tap the pins or the tools to learn more")
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.parchment)
                    }
                    .padding(BrandTokens.Space.s3)
                    .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.85)))
                    .padding(.top, BrandTokens.Space.s9)
                    Spacer()
                }
                .transition(.opacity)
            }

            // Annotation card
            if let key = arController.selectedAnnotation,
               let info = Self.annotationTexts[key] {
                VStack {
                    Spacer()
                    VStack(spacing: BrandTokens.Space.s3) {
                        HStack(spacing: BrandTokens.Space.s2) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(BrandTokens.Color.brass)
                            Text(info.title)
                                .font(.system(.title2, design: .serif).bold())
                                .foregroundStyle(BrandTokens.Color.sediment)
                        }
                        Text(info.body)
                            .font(.system(.callout, design: .serif))
                            .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)

                        BrassButton(title: "Close", systemImage: "xmark", prominence: .secondary, fullWidth: false) {
                            arController.selectedAnnotation = nil
                        }
                        .padding(.top, 2)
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
        }
        // Back to wherever the study was opened from (notebook or gallery)
        .overlay(alignment: .topLeading) {
            BrassIconButton(systemImage: "chevron.left", label: "Back") {
                let target = coordinator.fieldStudyReturn
                coordinator.fieldStudyReturn = .notebook
                coordinator.advance(to: target)
            }
            .padding(.leading, BrandTokens.Space.s4)
            .padding(.top, BrandTokens.Space.s4)
        }
        .animation(BrandTokens.Motion.standard, value: arController.hasFoundTarget)
        .animation(BrandTokens.Motion.standard, value: arController.selectedAnnotation)
        .preferredColorScheme(.dark)
        .onChange(of: arController.hasFoundTarget) { _, placed in
            guard placed else { return }
            SoundEngine.shared.play("ar-place", volume: 0.8)
        }
    }
}
