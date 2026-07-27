import SwiftUI

/// A thin horizontal divider in the brass accent colour.
struct BrassDivider: View {
    var body: some View {
        Rectangle()
            .fill(BrandTokens.Color.brass.opacity(0.35))
            .frame(maxWidth: .infinity)
            .frame(height: 0.75)
            .padding(.horizontal, BrandTokens.Space.s5)
    }
}
