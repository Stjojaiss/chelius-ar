import SwiftUI

/// Animates a RibbonLabel unrolling from the leading edge on appearance.
struct RibbonUnfurl: View {
    let text: String
    @State private var isVisible = false

    var body: some View {
        RibbonLabel(text: text)
            .scaleEffect(x: isVisible ? 1 : 0, anchor: .leading)
            .opacity(isVisible ? 1 : 0)
            .onAppear {
                withAnimation(BrandTokens.Motion.standard.delay(0.2)) {
                    isVisible = true
                }
            }
    }
}
