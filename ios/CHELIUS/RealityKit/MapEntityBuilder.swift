import RealityKit
import SwiftUI
import UIKit

/// Builds the AR map for the map-reveal moment: Chelius's hand-drawn
/// Felsenmeer map as a parchment sheet lying on the detected ground,
/// unrolling once placed. The texture is the same SwiftUI-drawn
/// IllustratedMapView the 2D fallback screen uses, rendered offscreen.
@MainActor
enum MapEntityBuilder {

    /// Map size on the tabletop. The table normalizes to ~1.1 m wide ×
    /// 0.72 m deep (FieldStudyBuilder.buildNormalizedTable), so 0.34×0.24
    /// read as a tiny scrap of paper on it — sized up to actually read as
    /// a map while leaving room for the tools beside it.
    private static let mapWidth: Float = 0.58
    private static let mapDepth: Float = 0.42

    static func build() -> Entity {
        let container = Entity()
        container.name = "map-container"

        // ── Table — the same field desk as FieldStudyBuilder, so the map
        //    reveal happens on Chelius's actual desk instead of the bare
        //    ground.
        let (table, top) = FieldStudyBuilder.buildNormalizedTable()
        CheliusEntityBuilder.addBlobShadow(to: table, radius: 0.5, opacity: 0.35)
        container.addChild(table)

        let sheet = ModelEntity(
            mesh: .generatePlane(width: mapWidth, depth: mapDepth, cornerRadius: 0.008),
            materials: [mapMaterial()])
        sheet.name = "map-sheet"
        sheet.position = SIMD3<Float>(0.06, top + 0.001, -0.05)
        sheet.orientation = simd_quatf(angle: -0.12, axis: [0, 1, 0])

        // Unroll: the sheet starts compressed along its depth and unfolds
        // once the anchor is placed (generic pop-in scales the container,
        // this adds the paper-unroll read on top).
        let restTransform = sheet.transform
        sheet.scale = SIMD3<Float>(1, 1, 0.06)
        container.addChild(sheet)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            sheet.move(to: restTransform, relativeTo: container, duration: 1.1, timingFunction: .easeOut)
        }

        // Animated brass marker hovering over the stone site (63% / 46%
        // of the map, matching the 2D pin) so the target reads in 3D too.
        let marker = makeMarker()
        marker.position = sheet.position + SIMD3<Float>(mapWidth * (0.63 - 0.5),
                                                         0.03,
                                                         mapDepth * (0.46 - 0.5))
        container.addChild(marker)

        // ── Chelius stands beside the desk, looking over the map ────────
        // Full scale, not shrunk: the table is built at its real ~0.74 m
        // desk height, so a shrunk Chelius made it read as chest-high.
        // True-to-life proportions read correctly next to a real table.
        if let chelius = CheliusEntityBuilder.buildClipEntity(named: "Meshy_AI_Animation_Breathing_Idle") {
            chelius.position = SIMD3<Float>(-0.75, 0, 0.05)
            chelius.orientation = simd_quatf(angle: .pi / 5, axis: [0, 1, 0])
            CheliusEntityBuilder.addBlobShadow(to: chelius, radius: 0.34, opacity: 0.85,
                                               surface: .floorAtOrigin)
            container.addChild(chelius)
        }

        // ── Hammer + Lupe rest on the table beside the map ───────────────
        if let hammer = FieldStudyBuilder.loadUSDZ("Hammer") {
            FieldStudyBuilder.fit(hammer, maxSize: 0.20)
            hammer.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                               * simd_quatf(angle: .pi / 2, axis: [0, 0, 1])
            FieldStudyBuilder.place(hammer, on: container, at: SIMD3<Float>(0.30, top, 0.12))
            CheliusEntityBuilder.addBlobShadow(to: hammer, radius: 0.1, opacity: 0.4, surface: .virtualSurface)
            container.addChild(hammer)
        }
        if let lupe = FieldStudyBuilder.loadUSDZ("lupe") ?? FieldStudyBuilder.loadUSDZ("Lupe") {
            FieldStudyBuilder.fit(lupe, maxSize: 0.15)
            // Default orientation already lies flat — no rotation needed.
            FieldStudyBuilder.place(lupe, on: container, at: SIMD3<Float>(0.30, top, -0.10))
            CheliusEntityBuilder.addBlobShadow(to: lupe, radius: 0.08, opacity: 0.4, surface: .virtualSurface)
            container.addChild(lupe)
        }

        ARSceneController.applyGroundingShadows(to: container)
        return container
    }

    // MARK: - Texture from SwiftUI

    private static func mapMaterial() -> RealityKit.Material {
        var material = PhysicallyBasedMaterial()
        material.roughness = .init(floatLiteral: 0.9)
        material.metallic = .init(floatLiteral: 0.0)

        let renderer = ImageRenderer(content: IllustratedMapView()
            .frame(width: 780, height: 560))
        // Map physically grew (0.34→0.58 m) but the render resolution
        // didn't, so the texture was stretched thinner and read blurrier
        // in AR — same texel budget over more area. Bump scale to keep
        // text/detail crisp at the new size.
        renderer.scale = 3
        if let cgImage = renderer.cgImage,
           let texture = try? TextureResource.generate(from: cgImage,
                                                       options: .init(semantic: .color)) {
            material.baseColor = .init(texture: .init(texture))
        } else {
            // Parchment-colored sheet if offscreen rendering ever fails.
            material.baseColor = .init(tint: UIColor(red: 0.87, green: 0.78, blue: 0.60, alpha: 1))
        }
        return material
    }

    // MARK: - Stone marker

    private static func makeMarker() -> Entity {
        let holder = Entity()
        holder.name = "map-marker"

        var mat = PhysicallyBasedMaterial()
        mat.baseColor = .init(tint: UIColor(red: 0.72, green: 0.18, blue: 0.10, alpha: 1))
        mat.roughness = .init(floatLiteral: 0.3)
        mat.emissiveColor = .init(color: UIColor(red: 0.72, green: 0.18, blue: 0.10, alpha: 1))
        mat.emissiveIntensity = 0.5

        // Inner bobber so the idle animation doesn't fight the holder's
        // placement position on the map.
        let bobber = Entity()
        bobber.name = "map-marker-bobber"
        holder.addChild(bobber)

        let head = ModelEntity(mesh: .generateSphere(radius: 0.012), materials: [mat])
        head.position.y = 0.028
        bobber.addChild(head)

        var poleMat = PhysicallyBasedMaterial()
        poleMat.baseColor = .init(tint: UIColor(red: 0.55, green: 0.42, blue: 0.20, alpha: 1))
        poleMat.roughness = .init(floatLiteral: 0.5)
        let pole = ModelEntity(
            mesh: .generateBox(width: 0.003, height: 0.028, depth: 0.003, cornerRadius: 0.001),
            materials: [poleMat])
        pole.position.y = 0.014
        bobber.addChild(pole)

        // Gentle idle bob so the marker draws the eye; the timer retires
        // itself once the marker leaves the scene.
        var timer: Timer?
        timer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: true) { [weak bobber] _ in
            Task { @MainActor in
                guard let bobber, bobber.scene != nil else {
                    timer?.invalidate()
                    return
                }
                var t = bobber.transform
                t.translation.y = t.translation.y > 0.004 ? 0 : 0.008
                bobber.move(to: t, relativeTo: bobber.parent, duration: 0.9,
                            timingFunction: .easeInOut)
            }
        }
        return holder
    }
}
