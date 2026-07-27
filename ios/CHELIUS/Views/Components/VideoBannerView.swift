import AVKit
import SwiftUI

/// Tappable editorial banner for a MediaLink: direct media URLs play in an
/// in-app sheet, external links (YouTube etc.) open in the browser.
struct VideoBannerView: View {
    let link: MediaLink

    @Environment(\.openURL) private var openURL
    @State private var showPlayer = false

    var body: some View {
        Button {
            guard let url = link.url else { return }
            if link.playsInApp {
                showPlayer = true
            } else {
                openURL(url)
            }
        } label: {
            HStack(spacing: BrandTokens.Space.s4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(BrandTokens.Color.brass.opacity(0.15))
                        .frame(width: 64, height: 64)
                    Image(systemName: link.systemImage)
                        .font(.system(size: 24))
                        .foregroundStyle(BrandTokens.Color.brass)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(link.title)
                        .font(.system(.callout, design: .serif).bold())
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .lineLimit(2)
                    Text(link.subtitle)
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.graniteMist)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: link.playsInApp ? "play.circle.fill" : "arrow.up.right.circle")
                    .font(.system(size: 22))
                    .foregroundStyle(BrandTokens.Color.brass.opacity(0.9))
            }
            .padding(BrandTokens.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                            .stroke(BrandTokens.Color.brass.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showPlayer) {
            if let url = link.url {
                VideoPlayer(player: AVPlayer(url: url))
                    .ignoresSafeArea()
            }
        }
    }
}
