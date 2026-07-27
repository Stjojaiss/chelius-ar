import SwiftUI

/// Chelius companion icon – decorative element used across onboarding and prompts.
struct CheliusCompanion: View {
    var size: CGFloat = 80

    var body: some View {
        Circle()
            .fill(BrandTokens.Color.quartzSurface)
            .overlay(
                Image(systemName: "magnifyingglass")
                    .font(.system(size: size * 0.38, weight: .light))
                    .foregroundStyle(BrandTokens.Color.brass)
            )
            .overlay(
                Circle().stroke(BrandTokens.Color.brass.opacity(0.45), lineWidth: 1)
            )
            .frame(width: size, height: size)
    }
}
