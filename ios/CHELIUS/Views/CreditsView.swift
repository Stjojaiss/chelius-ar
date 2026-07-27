import SwiftUI

struct CreditsView: View {
    @EnvironmentObject private var coord: AppCoordinator

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            ScrollView {
                VStack(spacing: BrandTokens.Space.s5) {
                    RibbonLabel(text: "Credits")
                        .padding(.top, BrandTokens.Space.s7)
                    creditRow(role: "Concept & Design", name: "CHELIUS Team")
                    BrassDivider()
                    creditRow(role: "Geological Sources", name: "Odenwald Geopark e.V.")
                    BrassDivider()
                    creditRow(role: "Historical Reference",
                              name: "Karl Chelius, Geologie von Hessen, 1888")
                    Spacer(minLength: BrandTokens.Space.s9)
                    BrassButton(title: "Back", systemImage: "chevron.left") {
                        coord.advance(to: .settings)
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s7)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func creditRow(role: String, name: String) -> some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s1) {
            Text(role)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
            Text(name)
                .font(BrandTokens.Typeface.body)
                .foregroundStyle(BrandTokens.Color.parchment)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
