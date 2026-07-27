import SwiftUI

/// An irregular rock-blob silhouette for locked collection slots — reads as
/// "a stone you haven't discovered yet" instead of an abstract "?".
/// Each variant is a different deterministic outline so the trophy wall
/// doesn't repeat the same shape.
struct StoneSilhouetteShape: Shape {
    let variant: Int

    func path(in rect: CGRect) -> Path {
        // Per-variant radius wobble (unit radii around the center, clockwise).
        let profiles: [[CGFloat]] = [
            [0.92, 1.00, 0.86, 0.95, 0.78, 0.90, 0.97, 0.82],
            [0.80, 0.95, 1.00, 0.84, 0.92, 0.76, 0.88, 0.96],
            [0.96, 0.82, 0.90, 1.00, 0.85, 0.94, 0.79, 0.88],
            [0.85, 0.92, 0.78, 0.88, 1.00, 0.90, 0.95, 0.80],
            [1.00, 0.87, 0.93, 0.80, 0.89, 0.97, 0.83, 0.91],
        ]
        let radii = profiles[abs(variant) % profiles.count]

        let center = CGPoint(x: rect.midX, y: rect.midY + rect.height * 0.06)
        let base = min(rect.width, rect.height) / 2

        // Slightly squashed like a weathered boulder.
        func point(_ i: Int) -> CGPoint {
            let angle = CGFloat(i) / CGFloat(radii.count) * 2 * .pi - .pi / 2
            let r = base * radii[i % radii.count]
            return CGPoint(x: center.x + cos(angle) * r,
                           y: center.y + sin(angle) * r * 0.78)
        }

        var path = Path()
        let count = radii.count
        // Smooth closed curve through the points (midpoint quad curves).
        func mid(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
            CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        }
        path.move(to: mid(point(0), point(1)))
        for i in 1...count {
            path.addQuadCurve(to: mid(point(i % count), point((i + 1) % count)),
                              control: point(i % count))
        }
        path.closeSubpath()
        return path
    }
}
