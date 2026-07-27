import SwiftUI

/// A horizontal gleam that animates across a surface to evoke polished brass.
struct BrassGleamSweep: View {
    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            LinearGradient(
                stops: [
                    .init(color: .clear,                                location: 0.0),
                    .init(color: BrandTokens.Color.brass.opacity(0.35), location: 0.5),
                    .init(color: .clear,                                location: 1.0),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geo.size.width * 0.4)
            .offset(x: geo.size.width * (phase + 0.5))
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(
                .linear(duration: 1.8)
                .repeatForever(autoreverses: false)
                .delay(0.5)
            ) { phase = 1 }
        }
    }
}
