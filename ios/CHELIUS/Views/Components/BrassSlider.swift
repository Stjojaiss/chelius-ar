import SwiftUI

/// A slider tinted with the brass accent colour.
struct BrassSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var label: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s1) {
            if !label.isEmpty {
                Text(label)
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
            }
            Slider(value: $value, in: range)
                .tint(BrandTokens.Color.brass)
        }
    }
}
