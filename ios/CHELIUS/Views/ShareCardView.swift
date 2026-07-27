import SwiftUI

struct ShareCardView: View {
    @EnvironmentObject private var coord: AppCoordinator

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            VStack(spacing: BrandTokens.Space.s6) {
                Spacer()
                RibbonLabel(text: "Share Your Find")
                if let artifact = coord.currentArtifact {
                    ParchmentCard {
                        Text(artifact.name)
                            .font(.system(.title3, design: .serif).italic())
                            .foregroundStyle(BrandTokens.Color.parchment)
                        Text(artifact.shortDescription)
                            .font(BrandTokens.Typeface.caption)
                            .foregroundStyle(BrandTokens.Color.graniteMist)
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                }
                Spacer()
                BrassButton(title: "Share", systemImage: "square.and.arrow.up") {
                    // Share sheet will be implemented here
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                BrassButton(title: "Done", systemImage: "checkmark") {
                    coord.enterGallery()
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.bottom, BrandTokens.Space.s7)
            }
        }
        .preferredColorScheme(.dark)
    }
}
