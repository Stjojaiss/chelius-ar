import SwiftUI

/// A full-width informational banner.
struct Banner: View {
    let message: String
    var systemImage: String = "info.circle"

    var body: some View {
        HStack(spacing: BrandTokens.Space.s3) {
            Image(systemName: systemImage)
                .foregroundStyle(BrandTokens.Color.brass)
            Text(message)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.parchment)
            Spacer()
        }
        .padding(BrandTokens.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.sm)
                .fill(BrandTokens.Color.quartzSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: BrandTokens.Radius.sm)
                        .stroke(BrandTokens.Color.brass.opacity(0.3), lineWidth: 0.75)
                )
        )
        .padding(.horizontal, BrandTokens.Space.s5)
    }
}
