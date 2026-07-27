import SwiftUI

/// A frosted-glass container styled with the CHELIUS palette.
struct ChelliusGlass<Content: View>: View {
    var cornerRadius: CGFloat = BrandTokens.Radius.card
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(BrandTokens.Color.brass.opacity(0.25), lineWidth: 0.75)
                    )
            )
    }
}
