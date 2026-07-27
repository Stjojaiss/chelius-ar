import SwiftUI

/// A parchment-styled speech bubble that displays a single dialogue line
/// and auto-fades out after the given duration.
struct DialogueBubbleView: View {
    let text: String
    let duration: TimeInterval
    var onFinished: (() -> Void)?

    @State private var opacity: Double = 0
    @State private var finished = false

    var body: some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s2) {
            // Chelius attribution tag
            Text("– Karl Chelius")
                .font(BrandTokens.Typeface.body)
                .foregroundStyle(BrandTokens.Color.brass)

            Text(text)
                .font(BrandTokens.Typeface.heading)
                .foregroundStyle(BrandTokens.Color.sediment)
                .fixedSize(horizontal: false, vertical: true)

            Text("Tap to continue ▸")
                .font(.system(size: 16))
                .foregroundStyle(BrandTokens.Color.sediment.opacity(0.4))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(BrandTokens.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.parchment)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .stroke(BrandTokens.Color.brass.opacity(0.5), lineWidth: 1)
        )
        .opacity(opacity)
        .contentShape(Rectangle())
        .onTapGesture { finish() }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { opacity = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                finish()
            }
        }
    }

    /// Fades out and hands over immediately so the next bubble fades in
    /// while this one disappears — no empty-screen gap between lines.
    private func finish() {
        guard !finished else { return }
        finished = true
        withAnimation(.easeOut(duration: 0.3)) { opacity = 0 }
        onFinished?()
    }
}
