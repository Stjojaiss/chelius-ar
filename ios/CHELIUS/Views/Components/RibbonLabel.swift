import SwiftUI

/// A decorative text label flanked by horizontal brass rules.
struct RibbonLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: BrandTokens.Space.s3) {
            rule
            Text(text)
                .font(BrandTokens.Typeface.caption.weight(.medium))
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundStyle(BrandTokens.Color.brass)
                .fixedSize()
            rule
        }
        .padding(.horizontal, BrandTokens.Space.s5)
    }

    private var rule: some View {
        Rectangle()
            .fill(BrandTokens.Color.brass.opacity(0.5))
            .frame(height: 0.75)
    }
}
