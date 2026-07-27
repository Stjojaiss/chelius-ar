import SwiftUI

/// A page-unfold entrance transition: scales from top + fades in.
struct PageUnfold: ViewModifier {
    let isVisible: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isVisible ? 1 : 0.94, anchor: .top)
            .opacity(isVisible ? 1 : 0)
            .animation(BrandTokens.Motion.standard, value: isVisible)
    }
}

extension View {
    func pageUnfold(isVisible: Bool) -> some View {
        modifier(PageUnfold(isVisible: isVisible))
    }
}
