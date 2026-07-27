import SwiftUI

/// A parchment-styled card container.
struct ParchmentCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s4) {
            content()
        }
        .padding(BrandTokens.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.parchment.opacity(0.93))
                .overlay(
                    RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                        .stroke(BrandTokens.Color.brass.opacity(0.65), lineWidth: 1.5)
                )
        )
    }
}
