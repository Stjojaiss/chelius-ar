import SwiftUI

/// Dramatic full-cover reveal animation with a magma-coloured flash.
struct MagmaReveal: ViewModifier {
    let isRevealed: Bool

    func body(content: Content) -> some View {
        content
            .overlay(
                Rectangle()
                    .fill(BrandTokens.Color.magma)
                    .opacity(isRevealed ? 0 : 1)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .animation(BrandTokens.Motion.standard, value: isRevealed)
            )
    }
}

extension View {
    func magmaReveal(isRevealed: Bool) -> some View {
        modifier(MagmaReveal(isRevealed: isRevealed))
    }
}
