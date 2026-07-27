import SwiftUI

/// Overlay HUD for the hammer minigame.
/// Shows a hit counter (0/5) and a crack progress bar.
struct HammerHUDView: View {
    let hitCount: Int
    let maxHits: Int
    let swingIntensity: Double  // 0…1, drives flash feedback

    private var progress: Double { Double(hitCount) / Double(maxHits) }

    var body: some View {
        VStack(spacing: BrandTokens.Space.s3) {
            // Hit counter
            HStack(spacing: BrandTokens.Space.s2) {
                ForEach(0..<maxHits, id: \.self) { i in
                    Image(systemName: i < hitCount ? "bolt.fill" : "bolt")
                        .font(.title2)
                        .foregroundStyle(i < hitCount ? BrandTokens.Color.magma : BrandTokens.Color.graniteMist)
                        .scaleEffect(i == hitCount - 1 ? 1.4 : 1.0)
                        .animation(.spring(response: 0.2, dampingFraction: 0.5), value: hitCount)
                }
            }

            // Crack progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(BrandTokens.Color.quartzSurface)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [BrandTokens.Color.magma, BrandTokens.Color.brass],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * progress, height: 8)
                        .animation(.spring(response: 0.3), value: progress)
                }
            }
            .frame(height: 8)

            Text(hitCount < maxHits
                 ? "\(maxHits - hitCount) more \(maxHits - hitCount == 1 ? "strike" : "strikes")!"
                 : "Stone cracked open!")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.parchment)
        }
        .padding(BrandTokens.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.sediment.opacity(0.85))
        )
        // Flash on swing
        .overlay(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.magma.opacity(swingIntensity * 0.35))
                .animation(.easeOut(duration: 0.1), value: swingIntensity)
        )
    }
}
