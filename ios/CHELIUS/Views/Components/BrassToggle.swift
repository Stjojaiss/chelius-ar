import SwiftUI

/// A toggle tinted with the brass accent colour.
struct BrassToggle: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(label, isOn: $isOn)
            .tint(BrandTokens.Color.brass)
            .foregroundStyle(BrandTokens.Color.parchment)
            .font(BrandTokens.Typeface.body)
    }
}
