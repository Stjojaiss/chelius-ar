import RealityKit
import UIKit

/// Assembles Chelius's field-study scene: the expedition table with the
/// cracked melaquartz diorite, his tools, a note sheet — and three tappable
/// brass annotation pins that explain the stone's minerals.
@MainActor
enum FieldStudyBuilder {

    /// Mineral annotations shown on the pins. Key = entity-name suffix.
    static let annotations: [(key: String, label: String)] = [
        ("feldspar",   "Feldspar"),
        ("quartz",     "Quartz"),
        ("hornblende", "Hornblende"),
    ]

    static func build() -> Entity {
        let root = Entity()
        root.name = "field-study"

        // ── Table ────────────────────────────────────────────────────────
        let (table, top) = buildNormalizedTable()
        CheliusEntityBuilder.addBlobShadow(to: table, radius: 0.5, opacity: 0.35)
        root.addChild(table)

        // ── Study stone: the real broken-open melaquartz diorite (same
        //    asset the hammer minigame swaps in after the last hit) —
        //    reads as "the stone you actually cracked", not a separate
        //    procedural stand-in. Falls back to the procedural study stone
        //    (with real mineral-zone anchors) if the USDZ isn't found.
        let stone: Entity
        var localAnchors: [String: SIMD3<Float>]
        let stoneScale: Float
        let usingBrokenStone: Bool
        if let broken = StoneEntityBuilder.loadBrokenStoneStandalone() {
            stone = broken
            fit(stone, maxSize: 0.30)  // bumped again per feedback — still small vs. the AR-scale hero prop
            stoneScale = 1.0            // fit() already baked scale in — anchors are root-space offsets
            usingBrokenStone = true
            localAnchors = [:]          // filled below, once the stone has a world position to offset from
        } else {
            let (proc, anchors) = CollectibleStoneEntityBuilder.buildStudyStone()
            stone = proc
            stoneScale = 1.15   // ≈ 24 cm wide on the table
            stone.scale = SIMD3<Float>(repeating: stoneScale)
            usingBrokenStone = false
            localAnchors = anchors
        }
        place(stone, on: root, at: SIMD3<Float>(0.0, top, -0.08))
        CheliusEntityBuilder.addBlobShadow(to: stone, radius: 0.16, opacity: 0.45, surface: .virtualSurface)
        root.addChild(stone)

        // The real USDZ has no named mineral zones, so approximate anchors
        // from its actual placed bounds (root-space, i.e. already scaled —
        // `visualBounds(relativeTo: stone)` would instead cancel the fit()
        // scale and return raw unscaled mesh units, sending pins flying off
        // to wherever that unscaled offset landed).
        if usingBrokenStone {
            let b = stone.visualBounds(relativeTo: root)
            let origin = stone.position
            localAnchors = [
                "feldspar":   SIMD3<Float>(b.min.x + b.extents.x * 0.22, b.max.y - b.extents.y * 0.1, b.center.z + b.extents.z * 0.15) - origin,
                "quartz":     SIMD3<Float>(b.max.x - b.extents.x * 0.22, b.max.y - b.extents.y * 0.1, b.center.z - b.extents.z * 0.10) - origin,
                "hornblende": SIMD3<Float>(b.center.x, b.max.y - b.extents.y * 0.05, b.max.z - b.extents.z * 0.18) - origin,
            ]
        }

        // ── Tools laid out around the stone ─────────────────────────────
        if let hammer = loadUSDZ("Hammer") {
            fit(hammer, maxSize: 0.22)
            hammer.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                               * simd_quatf(angle: .pi / 2, axis: [0, 0, 1])
            place(hammer, on: root, at: SIMD3<Float>(-0.30, top, 0.10))
            CheliusEntityBuilder.addBlobShadow(to: hammer, radius: 0.1, opacity: 0.4, surface: .virtualSurface)
            hammer.name = "tool-hammer"
            hammer.generateCollisionShapes(recursive: true)
            root.addChild(hammer)
        }
        if let lupe = loadUSDZ("lupe") ?? loadUSDZ("Lupe") {
            fit(lupe, maxSize: 0.16)
            // Default orientation already lies flat (verified: Y-extent is
            // the thin axis) — the old -90° X rotation stood it up instead.
            place(lupe, on: root, at: SIMD3<Float>(0.26, top, 0.12))
            CheliusEntityBuilder.addBlobShadow(to: lupe, radius: 0.08, opacity: 0.4, surface: .virtualSurface)
            lupe.name = "tool-lupe"
            lupe.generateCollisionShapes(recursive: true)
            root.addChild(lupe)
        }
        if let notebook = loadUSDZ("Notebook chelius") {
            fit(notebook, maxSize: 0.18)
            notebook.orientation = simd_quatf(angle: 0.35, axis: [0, 1, 0])
            place(notebook, on: root, at: SIMD3<Float>(0.30, top, -0.12))
            CheliusEntityBuilder.addBlobShadow(to: notebook, radius: 0.09, opacity: 0.4, surface: .virtualSurface)
            notebook.name = "tool-notebook"
            notebook.generateCollisionShapes(recursive: true)
            root.addChild(notebook)
        }

        // ── Easter egg: a mysterious empty wine bottle, tucked half out of
        //    sight — a small nod to Chelius's less scholarly habits.
        do {
            let bottle = loadUSDZ("wine-bottle") ?? loadUSDZ("Wine Bottle") ?? fallbackWineBottle()
            fit(bottle, maxSize: 0.14)
            place(bottle, on: root, at: SIMD3<Float>(-0.32, top, -0.20))
            CheliusEntityBuilder.addBlobShadow(to: bottle, radius: 0.06, opacity: 0.4, surface: .virtualSurface)
            bottle.name = "tool-winebottle"
            bottle.generateCollisionShapes(recursive: true)
            root.addChild(bottle)
        }

        // ── Note sheet (parchment plane; gets the diary texture later) ──
        let sheetMesh = MeshResource.generatePlane(width: 0.16, depth: 0.22)
        var sheetMat = PhysicallyBasedMaterial()
        sheetMat.baseColor = .init(tint: UIColor(red: 0.96, green: 0.92, blue: 0.82, alpha: 1))
        sheetMat.roughness = .init(floatLiteral: 0.9)
        if let tex = try? TextureResource.load(named: "diary-page") {
            sheetMat.baseColor = .init(texture: .init(tex))
        }
        let sheet = ModelEntity(mesh: sheetMesh, materials: [sheetMat])
        sheet.position = SIMD3<Float>(-0.26, top + 0.001, -0.14)
        sheet.orientation = simd_quatf(angle: -0.25, axis: [0, 1, 0])
        root.addChild(sheet)

        // ── Collected side finds join the study table ───────────────────
        let collected = ProgressStore.shared.progress.collectedArtifactIDs
        let sideFinds: [(id: String, kind: Artifact.Kind, pos: SIMD3<Float>)] = [
            ("buntsandstein",  .buntsandstein, SIMD3<Float>(-0.14, top, 0.20)),
            ("granite-quartz", .graniteQuartz, SIMD3<Float>( 0.00, top, 0.24)),
            ("fern-fossil",    .fernFossil,    SIMD3<Float>( 0.14, top, 0.20)),
        ]
        for find in sideFinds where collected.contains(find.id) {
            let stone = CollectibleStoneEntityBuilder.build(kind: find.kind)
            fit(stone, maxSize: 0.11)
            place(stone, on: root, at: find.pos)
            CheliusEntityBuilder.addAutoBlobShadow(to: stone, opacity: 0.4,
                                                   surface: .virtualSurface)
            stone.name = "study-\(find.id)"
            root.addChild(stone)
        }

        // ── Annotation pins, anchored to the actual mineral zones ───────
        let pinRises: [String: Float] = ["feldspar": 0.12, "quartz": 0.16, "hornblende": 0.10]
        for annotation in annotations {
            guard let local = localAnchors[annotation.key] else { continue }
            // Local anchor → root space (uniform scale + stone position).
            let world = stone.position + local * stoneScale
            let rise = pinRises[annotation.key] ?? 0.12
            root.addChild(makePin(key: annotation.key,
                                  label: annotation.label,
                                  at: SIMD3<Float>(world.x, world.y + rise, world.z),
                                  anchorY: world.y))
        }

        root.generateCollisionShapes(recursive: true)
        ARSceneController.applyGroundingShadows(to: root)
        return root
    }

    // MARK: - Pins

    /// Brass sphere + label + thin leader line down toward the stone.
    private static func makePin(key: String, label: String,
                                at position: SIMD3<Float>, anchorY: Float) -> Entity {
        let pin = Entity()
        pin.name = "pin-\(key)"
        pin.position = position

        var brass = PhysicallyBasedMaterial()
        brass.baseColor = .init(tint: UIColor(red: 0.88, green: 0.72, blue: 0.42, alpha: 1))
        brass.metallic = .init(floatLiteral: 0.9)
        brass.roughness = .init(floatLiteral: 0.25)
        brass.emissiveColor = .init(color: UIColor(red: 0.5, green: 0.4, blue: 0.2, alpha: 1))
        brass.emissiveIntensity = 0.6

        let head = ModelEntity(mesh: MeshResource.generateSphere(radius: 0.014),
                               materials: [brass])
        head.name = "pin-\(key)-head"
        pin.addChild(head)

        // Leader line down to the stone
        let drop = position.y - anchorY
        let line = ModelEntity(mesh: MeshResource.generateBox(width: 0.0015,
                                                              height: drop,
                                                              depth: 0.0015),
                               materials: [UnlitMaterial(color: UIColor(red: 0.88, green: 0.72,
                                                                        blue: 0.42, alpha: 0.7))])
        line.position.y = -drop / 2
        pin.addChild(line)

        // Label plate
        let textMesh = MeshResource.generateText(label,
                                                 extrusionDepth: 0.001,
                                                 font: .systemFont(ofSize: 0.028, weight: .semibold),
                                                 containerFrame: .zero,
                                                 alignment: .center,
                                                 lineBreakMode: .byWordWrapping)
        let text = ModelEntity(mesh: textMesh,
                               materials: [UnlitMaterial(color: UIColor(red: 0.96, green: 0.92,
                                                                        blue: 0.82, alpha: 1))])
        let tb = text.visualBounds(relativeTo: nil)
        text.position = SIMD3<Float>(-tb.extents.x / 2, 0.022, 0)
        pin.addChild(text)

        // Billboard so the label always faces the camera (iOS 18+; on 17 the
        // pin stays world-oriented, which is still readable).
        if #available(iOS 18.0, *) {
            pin.components.set(BillboardComponent())
        }

        pin.generateCollisionShapes(recursive: true)
        return pin
    }

    // MARK: - Helpers

    /// Loads/builds the field table, normalized to ~0.9 m width and a real
    /// working height (~0.74 m), standing on the floor. Shared with
    /// MapEntityBuilder so the map-reveal moment uses the same desk.
    static func buildNormalizedTable() -> (table: Entity, topY: Float) {
        let table = loadUSDZ("FieldTable") ?? fallbackTable()
        let raw = table.visualBounds(relativeTo: nil)
        if raw.extents.x > 0.001, raw.extents.y > 0.001 {
            // Pick ONE scale factor, not two compounded ones — applying a
            // width-fit factor and then a height-fit factor on top of it
            // (old code) multiplies them together and blows past both
            // targets. Use whichever single factor gets closer to a real
            // ~0.74 m desk height without shrinking width below reason.
            // Bumped ~18% per feedback — table read as too small/low.
            let widthFactor = 1.06 / raw.extents.x
            let heightFactor = 0.87 / raw.extents.y
            table.scale = SIMD3<Float>(repeating: max(widthFactor, heightFactor))
        }
        let bounds = table.visualBounds(relativeTo: nil)
        table.position.y = -bounds.min.y
        let top = table.visualBounds(relativeTo: nil).max.y + 0.002
        return (table, top)
    }

    static func fit(_ entity: Entity, maxSize: Float) {
        let b = entity.visualBounds(relativeTo: nil)
        let largest = max(b.extents.x, max(b.extents.y, b.extents.z))
        guard largest > 0.001 else { return }
        entity.scale *= SIMD3<Float>(repeating: maxSize / largest)
    }

    /// Positions the entity so its (post-fit) bottom rests at `at.y`.
    static func place(_ entity: Entity, on root: Entity, at: SIMD3<Float>) {
        entity.position = at
        let b = entity.visualBounds(relativeTo: root)
        entity.position.y += at.y - b.min.y
    }

    static func loadUSDZ(_ name: String) -> Entity? {
        for sub in [nil, "Carl Chelius", "Models", "Models/Carl Chelius"] {
            let url = sub == nil
                ? Bundle.main.url(forResource: name, withExtension: "usdz")
                : Bundle.main.url(forResource: name, withExtension: "usdz", subdirectory: sub!)
            if let url, let e = try? Entity.load(contentsOf: url) { return e }
        }
        return nil
    }

    private static func fallbackTable() -> Entity {
        var wood = PhysicallyBasedMaterial()
        wood.baseColor = .init(tint: UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1))
        wood.roughness = .init(floatLiteral: 0.7)
        let top = ModelEntity(mesh: MeshResource.generateBox(width: 0.9, height: 0.04,
                                                             depth: 0.6, cornerRadius: 0.01),
                              materials: [wood])
        top.position.y = 0.72
        let e = Entity()
        e.addChild(top)
        for x: Float in [-0.4, 0.4] {
            for z: Float in [-0.25, 0.25] {
                let leg = ModelEntity(mesh: MeshResource.generateBox(width: 0.05, height: 0.72,
                                                                     depth: 0.05),
                                      materials: [wood])
                leg.position = SIMD3<Float>(x, 0.36, z)
                e.addChild(leg)
            }
        }
        return e
    }

    /// Simple procedural glass bottle — dark green, empty, on its side isn't
    /// needed; standing is enough for a background easter egg with no USDZ.
    private static func fallbackWineBottle() -> Entity {
        var glass = PhysicallyBasedMaterial()
        glass.baseColor = .init(tint: UIColor(red: 0.05, green: 0.16, blue: 0.09, alpha: 1))
        glass.roughness = .init(floatLiteral: 0.15)
        glass.metallic = .init(floatLiteral: 0.0)
        glass.blending = .transparent(opacity: .init(floatLiteral: 0.85))

        // generateCylinder is iOS 18+ — rounded boxes read close enough as
        // a bottle silhouette and stay on the iOS 17 floor.
        let body = ModelEntity(mesh: .generateBox(width: 0.044, height: 0.10, depth: 0.044,
                                                  cornerRadius: 0.018),
                               materials: [glass])
        body.position.y = 0.05
        let shoulder = ModelEntity(mesh: .generateBox(width: 0.024, height: 0.02, depth: 0.024,
                                                       cornerRadius: 0.008),
                                   materials: [glass])
        shoulder.position.y = 0.11
        let neck = ModelEntity(mesh: .generateBox(width: 0.014, height: 0.045, depth: 0.014,
                                                   cornerRadius: 0.005),
                               materials: [glass])
        neck.position.y = 0.1425

        let e = Entity()
        e.addChild(body)
        e.addChild(shoulder)
        e.addChild(neck)
        return e
    }
}
