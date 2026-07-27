import SwiftUI

/// A full-screen scrollable sheet with the parchment/sediment background.
struct ParchmentSheet<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: BrandTokens.Space.s5) {
                    content()
                }
                .padding(BrandTokens.Space.s5)
            }
        }
        .preferredColorScheme(.dark)
    }
}
