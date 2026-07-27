import SwiftUI

/// Real-world safety warning: never strike actual stones. Designed as a clear
/// warning page (prohibition pictogram + magma accent), not just another step.
struct GeoparkAgreementView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @State private var pulse = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [SwiftUI.Color(red: 0.10, green: 0.08, blue: 0.07),
                         BrandTokens.Color.sediment],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: BrandTokens.Space.s5) {
                Spacer()

                // Prohibition pictogram — "no hammering on stone"
                ZStack {
                    Circle()
                        .fill(BrandTokens.Color.quartzSurface)
                        .frame(width: 172, height: 172)
                    Circle()
                        .stroke(BrandTokens.Color.magma.opacity(0.55), lineWidth: 2)
                        .frame(width: 172, height: 172)
                        .scaleEffect(pulse ? 1.07 : 1.0)
                        .opacity(pulse ? 0.35 : 0.85)
                    Image(systemName: "hammer.fill")
                        .font(.system(size: 54))
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .rotationEffect(.degrees(-18))
                    Image(systemName: "nosign")
                        .font(.system(size: 108, weight: .regular))
                        .foregroundStyle(BrandTokens.Color.magma)
                }

                Text("WARNING")
                    .font(.system(size: 17, weight: .bold))
                    .tracking(2.5)
                    .foregroundStyle(BrandTokens.Color.magma)

                Text("Never Strike a Real Stone")
                    .font(.system(.title, design: .serif).bold())
                    .foregroundStyle(BrandTokens.Color.parchment)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
                    rule("hammer.fill", "The hammering happens only in AR — never on real rock.")
                    rule("leaf.fill", "Leave every stone exactly where it lies.")
                    rule("eye.fill", "A protected UNESCO Geopark — observe and wonder.")
                }
                .padding(BrandTokens.Space.s5)
                .background(
                    RoundedRectangle(cornerRadius: BrandTokens.Radius.lg)
                        .fill(BrandTokens.Color.quartzSurface.opacity(0.55))
                )
                .padding(.horizontal, BrandTokens.Space.s5)

                Spacer()

                BrassButton(title: "I'll Protect the Geopark", systemImage: "hand.raised.fill") {
                    coord.advance(to: .introCutscene)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.bottom, BrandTokens.Space.s7)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private func rule(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: BrandTokens.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(BrandTokens.Color.brass)
                .frame(width: 22)
            Text(text)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.parchment.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
