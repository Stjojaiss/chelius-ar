import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @ObservedObject private var prefs = Preferences.shared
    @State private var showResetConfirmation = false

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: BrandTokens.Space.s5) {
                    RibbonLabel(text: "Settings")
                        .padding(.top, BrandTokens.Space.s7)

                    // ── App Settings ─────────────────────────────────────
                    VStack(spacing: BrandTokens.Space.s4) {
                        BrassToggle(label: "Sound", isOn: $prefs.audioEnabled)
                        BrassDivider()
                        BrassToggle(label: "Vibration", isOn: $prefs.hapticsEnabled)
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)

                    BrassDivider().padding(.horizontal, BrandTokens.Space.s5)

                    // ── Dev / Test ────────────────────────────────────────
                    VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
                        Text("DEV")
                            .font(BrandTokens.Typeface.caption.weight(.semibold))
                            .tracking(2)
                            .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.5))
                            .padding(.horizontal, BrandTokens.Space.s5)

                        devButton("AR: Chelius Meeting")   { coord.advance(to: .cheliusMeeting) }
                        devButton("AR: Hammer Finder")     { coord.advance(to: .arToolFinder(.hammer)) }
                        devButton("AR: Lupe Finder")       { coord.advance(to: .arToolFinder(.lupe)) }
                        devButton("AR: Hammer Minigame")   { coord.advance(to: .hammerMinigame) }
                        devButton("AR: Lupe Minigame")     { coord.advance(to: .lupeMinigame) }

                        Button {
                            showResetConfirmation = true
                        } label: {
                            Text("⚠ Reset progress & restart")
                                .font(BrandTokens.Typeface.caption.weight(.semibold))
                                .foregroundStyle(.red.opacity(0.75))
                                .padding(.horizontal, BrandTokens.Space.s5)
                        }
                        .confirmationDialog(
                            "Reset all progress?",
                            isPresented: $showResetConfirmation,
                            titleVisibility: .visible
                        ) {
                            Button("Reset Journey", role: .destructive) {
                                ProgressStore.shared.reset()
                                coord.advance(to: .permissions)
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This will erase your entire journey — collected tools, field notes, and discoveries. This cannot be undone.")
                        }
                    }

                    BrassDivider().padding(.horizontal, BrandTokens.Space.s5)

                    // ── Credits / Back ────────────────────────────────────
                    BrassButton(title: "Credits", systemImage: "info.circle", prominence: .secondary) {
                        coord.advance(to: .credits)
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)

                    BrassButton(title: "Back", systemImage: "chevron.left") {
                        coord.advance(to: .permissions)
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s7)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func devButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("▶ \(label)")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.brass.opacity(0.8))
                .padding(.horizontal, BrandTokens.Space.s5)
        }
    }
}
