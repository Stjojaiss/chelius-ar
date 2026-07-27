import SwiftUI

/// Magnifying-glass overlay with a fixed, centered lens.
/// The lens stays in the middle of the screen — the user moves their phone to look through it.
/// A short brass stem hangs straight down from the lens.
/// Zoom is driven externally (via `HorizontalLupeSlider`) — not by camera distance.
struct LupeOverlayView: View {
    let zoomLevel: Double     // 0…1, updated by the parent via setManualLupeZoom

    private let lupeSize: CGFloat = 260

    var body: some View {
        GeometryReader { geo in
            let lensPos = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.42)
            ZStack {
                // Dark vignette with circular cutout at fixed lens position
                darkVignette(lensPos: lensPos, size: geo.size)

                // Subtle blue lens tint that brightens with zoom
                lensTint(at: lensPos)

                // Fixed brass stem hanging straight down from lens to bottom
                stemLine(lensPos: lensPos, screenHeight: geo.size.height)

                // Brass ring + inner highlight
                brassRing(at: lensPos)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Sub-views

    private func darkVignette(lensPos: CGPoint, size: CGSize) -> some View {
        Color.black.opacity(0.60)
            .ignoresSafeArea()
            .mask(
                ZStack {
                    Rectangle()
                    Circle()
                        .frame(width: lupeSize, height: lupeSize)
                        .position(lensPos)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                .drawingGroup()
            )
    }

    private func lensTint(at pos: CGPoint) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 0.75, green: 0.90, blue: 1.0).opacity(zoomLevel * 0.32),
                        Color(red: 0.60, green: 0.80, blue: 1.0).opacity(zoomLevel * 0.08)
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: lupeSize / 2
                )
            )
            .frame(width: lupeSize, height: lupeSize)
            .position(pos)
    }

    /// Short vertical stem from lens bottom to near bottom of screen.
    private func stemLine(lensPos: CGPoint, screenHeight: CGFloat) -> some View {
        let stemTop    = CGPoint(x: lensPos.x, y: lensPos.y + lupeSize / 2 - 6)
        let stemBottom = CGPoint(x: lensPos.x, y: screenHeight - 40)
        return Path { path in
            path.move(to: stemTop)
            path.addLine(to: stemBottom)
        }
        .stroke(
            LinearGradient(
                colors: [BrandTokens.Color.brass.opacity(0.5), BrandTokens.Color.brass],
                startPoint: .bottom,
                endPoint: .top
            ),
            style: StrokeStyle(lineWidth: 10, lineCap: .round)
        )
    }

    private func brassRing(at pos: CGPoint) -> some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [BrandTokens.Color.brass,
                                 BrandTokens.Color.brass.opacity(0.55),
                                 BrandTokens.Color.brass],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 14
                )
                .frame(width: lupeSize, height: lupeSize)
                .position(pos)

            Circle()
                .stroke(Color.white.opacity(0.28), lineWidth: 2)
                .frame(width: lupeSize - 16, height: lupeSize - 16)
                .position(pos)
        }
    }
}

/// Horizontal zoom slider — sits at the bottom of the screen within easy
/// thumb reach. Drag right to magnify.
struct HorizontalLupeSlider: View {
    @Binding var value: Double

    private let trackWidth: CGFloat = 250
    private let thumbSize:  CGFloat = 40

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "minus.magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(BrandTokens.Color.graniteMist)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: trackWidth, height: 8)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [BrandTokens.Color.brass.opacity(0.6),
                                     BrandTokens.Color.brass],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, trackWidth * value), height: 8)
                    .animation(.interactiveSpring(), value: value)

                ZStack {
                    Circle()
                        .fill(BrandTokens.Color.brass)
                        .frame(width: thumbSize, height: thumbSize)
                        .shadow(color: BrandTokens.Color.brass.opacity(0.55), radius: 8)
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.black.opacity(0.65))
                }
                .offset(x: trackWidth * value - thumbSize / 2)
                .animation(.interactiveSpring(), value: value)
            }
            .frame(width: trackWidth, height: thumbSize)
            .contentShape(Rectangle().inset(by: -16))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let clamped = max(0, min(trackWidth, drag.location.x))
                        value = Double(clamped / trackWidth)
                    }
            )

            Image(systemName: "plus.magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(BrandTokens.Color.brass)
        }
        .padding(.horizontal, BrandTokens.Space.s4)
        .padding(.vertical, BrandTokens.Space.s3)
        .background(Capsule().fill(BrandTokens.Color.sediment.opacity(0.75)))
    }
}
