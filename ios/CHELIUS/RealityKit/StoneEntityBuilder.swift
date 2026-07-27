import RealityKit
import UIKit

/// RealityKit-Port von StoneGeometryBuilder.
///
/// Model-Swap-Sequenz (wie im SceneKit-Original):
///   1. buildMelaquarzdiorit()  → "stone with earth .usdz"  (Placement + Hammer-Phase)
///   2. swapToBroken(in:)       → "stone more broken.usdz"  (nach letztem Hammerschlag)
///   3. buildCrystalStone()     → "melaquarzdiorite.usdz"   (Lupe-Phase, standalone)
///
/// Container "stone-container" hält die Weltposition, nur das innere
/// "stone-visual"-Child wird getauscht.
@MainActor
enum StoneEntityBuilder {

    // MARK: - Build

    /// Container mit dem initialen Stein-mit-Erde-Modell als Visual-Child.
    static func buildMelaquarzdiorit() -> Entity {
        let container = Entity()
        container.name = "stone-container"

        let visual = loadInitialStone()
        visual.name = "stone-visual"
        container.addChild(visual)
        CheliusEntityBuilder.addBlobShadow(to: container, radius: 0.14)
        container.generateCollisionShapes(recursive: true)
        return container
    }

    /// Kristall-Detail-Variante — für das standalone Lupe-Minigame
    /// (Resume-from-Progress-Pfad).
    static func buildCrystalStone() -> Entity {
        let container = Entity()
        container.name = "stone-container"

        let visual = loadCrystalVisual()
        visual.name = "stone-visual"
        container.addChild(visual)
        CheliusEntityBuilder.addBlobShadow(to: container, radius: 0.14)
        container.generateCollisionShapes(recursive: true)
        return container
    }

    // MARK: - Crack Animation

    /// Progressiver Crack-Effekt (progress 0…1): Scale-Pulse auf dem Container
    /// + Emissive-Anstieg (rot-orange) über alle Materialien des Visuals.
    static func applyCrack(to stone: Entity, progress: Double) {
        let clamped = max(0, min(1, progress))

        // Scale-Pulse — wie Original: 1 + 0.04 * sin(π·t)
        let punch = Float(1 + 0.04 * sin(.pi * clamped))
        stone.scale = SIMD3<Float>(repeating: punch)

        let visual = stone.children.first(where: { $0.name == "stone-visual" }) ?? stone
        let t = CGFloat(clamped)
        let glow = UIColor(red: 0.93 * t, green: 0.20 * t, blue: 0.05 * t, alpha: 1)
        applyEmissive(to: visual, color: glow, intensity: Float(clamped) * 0.7)
    }

    /// Loads the real "broken open" stone model on its own (same asset
    /// `swapToBroken` swaps in mid-minigame) — for scenes like the field
    /// table that want to display the actual cracked stone instead of the
    /// separate procedural study-stone stand-in.
    static func loadBrokenStoneStandalone() -> Entity? {
        loadUSDZ(named: "stone more broken") ?? loadUSDZ(named: "broken stone rough")
    }

    // MARK: - Model Swap

    /// Ersetzt das Visual durch das zerbrochene Modell (nach letztem Hammerschlag).
    /// Hinweis: kein Crossfade wie in SceneKit — OpacityComponent ist iOS 18+,
    /// daher harter Swap.
    static func swapToBroken(in stone: Entity) {
        guard stone.name == "stone-container" else { return }
        let old = stone.children.first(where: { $0.name == "stone-visual" })

        // "stone more broken" zuerst, dann "broken stone rough" (Namen wie Original)
        let broken = loadUSDZ(named: "stone more broken")
                  ?? loadUSDZ(named: "broken stone rough")
                  ?? buildProceduralBroken()
        broken.scale = SIMD3<Float>(repeating: 0.75)   // wie initialer Stein
        broken.position.y = 0.12                       // über AR-Boden anheben
        broken.name = "stone-visual"
        CheliusEntityBuilder.applyGroundingShadow(to: broken)

        old?.removeFromParent()
        stone.addChild(broken)
        stone.generateCollisionShapes(recursive: true)
    }

    // MARK: - Crystal Sparkle

    /// Emissive-Puls auf Kristall-Einschlüssen (0…1).
    /// Prozedurale "crystal-*"-Children direkt; USDZ-Modelle bekommen einen
    /// dezenten blau-weißen Emissive-Tint über alle Materialien.
    /// World-space center of the crystal patch so the AR controller can
    /// check whether the camera is actually pointed at it — the reveal
    /// used to be driven purely by zoom level with zero regard for aim,
    /// so "finding" crystals worked no matter where the phone pointed.
    static func crystalClusterWorldCenter(in stone: Entity) -> SIMD3<Float>? {
        guard stone.name == "stone-container" else { return nil }
        let visual = stone.children.first(where: { $0.name == "stone-visual" }) ?? stone
        guard let cluster = visual.children.first(where: { $0.name == "crystal-cluster" }) else { return nil }
        return cluster.convert(position: .zero, to: nil)
    }

    static func setCrystalSparkle(on stone: Entity, intensity: Double) {
        guard stone.name == "stone-container" else { return }
        let visual = stone.children.first(where: { $0.name == "stone-visual" }) ?? stone
        var crystals = collectEntities(in: visual) { $0.name.hasPrefix("crystal-") }

        // USDZ stones have no crystal sub-meshes — attach a procedural
        // crystal cluster once, nestled in the crack area, instead of
        // tinting the whole rock (which just turned the model blue).
        if crystals.isEmpty {
            crystals = ensureCrystalCluster(in: visual)
        }

        let zoom = max(0, min(1, intensity))
        for (i, crystal) in crystals.enumerated() {
            // Each crystal has its own reveal threshold spread across the
            // zoom range, so they pop in one by one as you search — not all
            // at once at the same 30% mark.
            let threshold = Double(Self.crystalRevealThreshold(index: i, count: crystals.count))
            let local = Float(max(0, min(1, (zoom - threshold) / 0.18)))
            let brightness = CGFloat(local)
            let color = UIColor(red: 0.80 + 0.05 * brightness,
                                green: 0.88 + 0.04 * brightness,
                                blue: 1.0,
                                alpha: 1)
            crystal.isEnabled = local > 0.01
            // Grow slightly as the loupe closes in — reads as "coming into focus".
            let base = crystalBaseScale(of: crystal)
            crystal.scale = base * (0.7 + 0.4 * local)
            // Gentle inner glow — the glass material does the visual work;
            // strong emissive made the crystals read as neon plastic.
            applyEmissive(to: crystal, color: color, intensity: local * 0.9)

            // One-time 3D sparkle burst the moment this crystal first
            // crosses into view — the old sparkle read as a flat 2D screen
            // overlay with no depth cue tying it to the actual crystal.
            if local > 0.05, !Self.sparkledCrystals.contains(ObjectIdentifier(crystal)) {
                Self.sparkledCrystals.insert(ObjectIdentifier(crystal))
                Self.fireSparkleBurst(at: crystal)
                // A tiny haptic tick per find — the visual burst alone was
                // easy to miss while concentrating on aiming the loupe, so
                // it wasn't clear a crystal had actually registered.
                HapticEngine.impact(.light)
                Self.onCrystalFound?(Self.sparkledCrystals.count, crystals.count)
            }
        }
    }

    /// Crystals that have already fired their one-time reveal burst this
    /// session — keyed by identity so re-entering a threshold band never
    /// re-triggers it.
    private static var sparkledCrystals = Set<ObjectIdentifier>()

    /// (found count, total count) — HammerMinigameView uses this to show a
    /// "3/16 crystals found" style readout so it's obvious the loupe search
    /// is actually registering finds.
    static var onCrystalFound: ((Int, Int) -> Void)?

    /// Call when a fresh lupe search begins (switchToLupeMode) so a replay
    /// re-fires the found-callback and haptics instead of silently skipping
    /// crystals already marked found from a previous run.
    static func resetCrystalTracking() {
        sparkledCrystals.removeAll()
    }

    /// Tiny bright motes that fly outward from a crystal and shrink away —
    /// a real 3D burst anchored at the crystal itself, on top of the
    /// existing 2D screen-space sparkle overlay.
    private static func fireSparkleBurst(at crystal: Entity) {
        guard let parent = crystal.parent else { return }
        var mat = UnlitMaterial(color: UIColor(red: 0.88, green: 0.94, blue: 1.0, alpha: 1))
        mat.blending = .transparent(opacity: .init(floatLiteral: 0.95))

        for i in 0..<6 {
            let mote = ModelEntity(mesh: .generateSphere(radius: 0.0016), materials: [mat])
            mote.position = crystal.position
            parent.addChild(mote)

            let angle = Float(i) / 6 * 2 * .pi + Float.random(in: -0.3...0.3)
            let dir = SIMD3<Float>(cos(angle), 1.1, sin(angle)) * Float.random(in: 0.016...0.026)
            var target = mote.transform
            target.translation += dir
            target.scale = SIMD3<Float>(repeating: 0.05)
            mote.move(to: target, relativeTo: parent, duration: 0.6, timingFunction: .easeOut)

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) { [weak mote] in
                mote?.removeFromParent()
            }
        }
    }

    /// Spreads crystal reveal thresholds across ~15%–75% zoom so they
    /// surface one at a time while searching, instead of all together.
    private static func crystalRevealThreshold(index: Int, count: Int) -> Float {
        guard count > 1 else { return 0.15 }
        let span: Float = 0.6
        return 0.15 + span * Float(index) / Float(count - 1)
    }

    /// Builds a small cluster of glassy quartz prisms inside the visual once.
    /// Faceted hexagonal columns with pyramidal tips and a translucent PBR
    /// material — reads as real milky quartz instead of glowing boxes.
    /// (The Meshy CrystalCluster.usdz was dropped: its crystals are baked
    /// flat-white into one mesh and look like paper.)
    private static func ensureCrystalCluster(in visual: Entity) -> [Entity] {
        if let existing = visual.children.first(where: { $0.name == "crystal-cluster" }) {
            return existing.children.map { $0 }
        }

        let cluster = Entity()
        cluster.name = "crystal-cluster"

        // Many tiny crystal "flecks" scattered across the crack — flatter
        // and more numerous than before (was 10 taller prisms that read as
        // standing spikes; user wants them to read as small sparkling
        // patches in the rock, not standalone objects sticking out).
        // (xz offset, yaw, lean, radius, height)
        var specs: [(x: Float, z: Float, yaw: Float, lean: Float, r: Float, h: Float)] = [
            ( 0.000, -0.004, 0.3, 0.10, 0.0040, 0.0095),
            ( 0.028, -0.020, 1.2, 0.45, 0.0035, 0.0080),
            (-0.026,  0.012, 2.4, 0.50, 0.0035, 0.0075),
            ( 0.014,  0.028, 4.1, 0.38, 0.0028, 0.0065),
            (-0.014, -0.030, 5.2, 0.55, 0.0028, 0.0060),
            ( 0.034,  0.010, 0.8, 0.65, 0.0022, 0.0050),
            (-0.034, -0.008, 3.5, 0.60, 0.0022, 0.0050),
            ( 0.042, -0.006, 2.0, 0.40, 0.0024, 0.0055),
            (-0.040,  0.024, 5.6, 0.48, 0.0024, 0.0055),
            ( 0.006,  0.040, 1.6, 0.35, 0.0028, 0.0065),
            ( 0.020,  0.002, 3.0, 0.30, 0.0022, 0.0050),
            (-0.020, -0.014, 0.6, 0.42, 0.0022, 0.0050),
            ( 0.038,  0.030, 2.7, 0.50, 0.0021, 0.0045),
            (-0.008,  0.018, 5.0, 0.33, 0.0021, 0.0045),
            (-0.038,  0.006, 1.0, 0.44, 0.0021, 0.0045),
            ( 0.010, -0.038, 4.5, 0.40, 0.0022, 0.0050),
            ( 0.044,  0.014, 1.8, 0.52, 0.0020, 0.0042),
            (-0.044, -0.018, 4.0, 0.46, 0.0020, 0.0042),
            ( 0.002,  0.022, 2.2, 0.36, 0.0024, 0.0055),
            (-0.002, -0.022, 5.8, 0.40, 0.0024, 0.0055),
            ( 0.030,  0.036, 0.5, 0.58, 0.0020, 0.0040),
            (-0.030, -0.036, 3.2, 0.54, 0.0020, 0.0040),
            ( 0.048, -0.030, 2.9, 0.48, 0.0018, 0.0038),
            (-0.048,  0.030, 5.4, 0.44, 0.0018, 0.0038),
        ]

        // Spread the original hand-placed cluster out too — it was a single
        // tight patch (±0.048), which read as "one spot" even with the
        // spiral fill added around it.
        let spreadFactor: Float = 1.5
        specs = specs.map { s in (x: s.x * spreadFactor, z: s.z * spreadFactor,
                                   yaw: s.yaw, lean: s.lean, r: s.r, h: s.h) }

        // Minigame needs a much denser, much wider field to search through —
        // fill in extra small flecks on a golden-angle spiral (even coverage,
        // no clustering) instead of hand-placing dozens more tuples. Radius
        // now spans most of the visible stone top, not a small central patch.
        let extraCount = 48
        let goldenAngle: Float = 2.399963
        for i in 0..<extraCount {
            let t = Float(i) / Float(extraCount - 1)
            let radius: Float = 0.015 + 0.060 * sqrt(t)
            let theta = Float(i) * goldenAngle
            let x = radius * cos(theta)
            let z = radius * sin(theta)
            let yaw = theta.truncatingRemainder(dividingBy: 6.28)
            let lean: Float = 0.30 + 0.30 * abs(sin(theta * 1.7))
            let r: Float = 0.0016 + 0.0012 * (1 - t)
            let h: Float = r * 2.1
            specs.append((x: x, z: z, yaw: yaw, lean: lean, r: r, h: h))
        }

        var mat = PhysicallyBasedMaterial()
        mat.baseColor = .init(tint: UIColor(red: 0.80, green: 0.85, blue: 0.92, alpha: 1))
        mat.roughness = .init(floatLiteral: 0.08)
        mat.metallic = .init(floatLiteral: 0.0)
        mat.blending = .transparent(opacity: .init(floatLiteral: 0.78))
        mat.faceCulling = .none   // show back facets through the glass

        for (i, s) in specs.enumerated() {
            guard let mesh = quartzMesh(radius: s.r, height: s.h, tip: s.h * 0.45) else { continue }
            let prism = ModelEntity(mesh: mesh, materials: [mat])
            prism.name = "crystal-prism-\(i)"
            prism.position = SIMD3<Float>(s.x, 0.042, s.z)
            prism.orientation = simd_quatf(angle: s.yaw, axis: [0, 1, 0])
                              * simd_quatf(angle: s.lean * 0.5, axis: [1, 0, 0.4])
            prism.isEnabled = false
            cluster.addChild(prism)
        }
        visual.addChild(cluster)
        return cluster.children.map { $0 }
    }

    /// Flat-shaded hexagonal prism with a pyramidal tip (base at y=0).
    /// Faceted normals are what make the crystal read as crystal.
    private static func quartzMesh(radius r: Float, height h: Float, tip: Float) -> MeshResource? {
        // Ring vertices
        var ring0: [SIMD3<Float>] = [], ring1: [SIMD3<Float>] = []
        for i in 0..<6 {
            let a = Float(i) / 6 * 2 * .pi
            ring0.append(SIMD3<Float>(r * cos(a), 0, r * sin(a)))
            ring1.append(SIMD3<Float>(r * cos(a), h, r * sin(a)))
        }
        let apex = SIMD3<Float>(0, h + tip, 0)
        let baseCenter = SIMD3<Float>(0, 0, 0)

        // Explode into flat-shaded triangles (unique verts per face)
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        var indices: [UInt32] = []
        func addTri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>) {
            var n = simd_cross(b - a, c - a)
            let len = simd_length(n)
            n = len > 0 ? n / len : SIMD3<Float>(0, 1, 0)
            for v in [a, b, c] {
                positions.append(v)
                normals.append(n)
                indices.append(UInt32(positions.count - 1))
            }
        }
        for i in 0..<6 {
            let j = (i + 1) % 6
            addTri(ring0[i], ring1[i], ring0[j])   // shaft
            addTri(ring0[j], ring1[i], ring1[j])
            addTri(ring1[i], apex, ring1[j])       // tip facet
            addTri(ring0[j], baseCenter, ring0[i]) // base cap
        }

        var descriptor = MeshDescriptor(name: "quartz")
        descriptor.positions = MeshBuffer(positions)
        descriptor.normals = MeshBuffer(normals)
        descriptor.primitives = .triangles(indices)
        return try? MeshResource.generate(from: [descriptor])
    }

    /// Base scale bookkeeping so the reveal animation is idempotent.
    private static var crystalBaseScales: [ObjectIdentifier: SIMD3<Float>] = [:]
    private static func crystalBaseScale(of crystal: Entity) -> SIMD3<Float> {
        let key = ObjectIdentifier(crystal)
        if let s = crystalBaseScales[key] { return s }
        crystalBaseScales[key] = crystal.scale
        return crystal.scale
    }

    // MARK: - Private Loaders

    private static func loadInitialStone() -> Entity {
        // Dateiname hat ein Leerzeichen vor der Extension: "stone with earth .usdz"
        if let e = loadUSDZ(named: "stone with earth ") ?? loadUSDZ(named: "stone with earth") {
            e.scale = SIMD3<Float>(repeating: 0.75)   // 5× Original — gut sichtbar in AR
            e.position.y = 0.12
            CheliusEntityBuilder.applyGroundingShadow(to: e)
            return e
        }
        // Fallback: Original-Modell + prozeduraler Erdsockel
        if let e = loadUSDZ(named: "melaquarzdiorite") {
            e.scale = SIMD3<Float>(repeating: 0.60)
            e.position.y = 0.12
            addEarthBase(to: e)
            CheliusEntityBuilder.applyGroundingShadow(to: e)
            return e
        }
        return buildProceduralStone()
    }

    private static func loadCrystalVisual() -> Entity {
        if let e = loadUSDZ(named: "melaquarzdiorite") {
            e.scale = SIMD3<Float>(repeating: 0.60)
            CheliusEntityBuilder.applyGroundingShadow(to: e)
            return e
        }
        let proc = buildProceduralStone()
        attachCrystals(to: proc)
        return proc
    }

    private static func loadUSDZ(named name: String) -> Entity? {
        var url = Bundle.main.url(forResource: name, withExtension: "usdz")
        if url == nil {
            for sub in ["Models", "Resources/Models"] {
                url = Bundle.main.url(forResource: name, withExtension: "usdz", subdirectory: sub)
                if url != nil { break }
            }
        }
        guard let url, let entity = try? Entity.load(contentsOf: url) else { return nil }
        return entity
    }

    // MARK: - Procedural Fallbacks (Maße/Farben wie SceneKit-Original)

    private static func buildProceduralStone() -> Entity {
        let root = Entity()

        var mat = PhysicallyBasedMaterial()
        mat.baseColor = .init(tint: UIColor(red: 0.15, green: 0.13, blue: 0.12, alpha: 1))
        mat.roughness = 0.85
        mat.metallic  = 0.05

        let node = ModelEntity(mesh: .generateSphere(radius: 0.12), materials: [mat])
        node.scale = SIMD3<Float>(1.0, 0.82, 0.95)
        if #available(iOS 18.0, *) {
            node.components.set(GroundingShadowComponent(castsShadow: true))
        }
        root.addChild(node)
        addEarthBase(to: root)
        return root
    }

    private static func buildProceduralBroken() -> Entity {
        let root = Entity()
        for i in 0..<3 {
            let w = Float.random(in: 0.05...0.09)
            let h = Float.random(in: 0.04...0.07)
            var mat = PhysicallyBasedMaterial()
            mat.baseColor = .init(tint: UIColor(red: 0.20, green: 0.17, blue: 0.15, alpha: 1))
            mat.roughness = 0.88
            let box = ModelEntity(
                mesh: .generateBox(width: w, height: h, depth: w, cornerRadius: w * 0.15),
                materials: [mat])
            let angle = Float(i) / 3.0 * Float.pi * 2
            box.position = SIMD3<Float>(cos(angle) * 0.04, -0.02, sin(angle) * 0.04)
            if #available(iOS 18.0, *) {
                box.components.set(GroundingShadowComponent(castsShadow: true))
            }
            root.addChild(box)
        }
        return root
    }

    // MARK: - Earth Base (prozedurale Fallback-Dekoration)

    private static func addEarthBase(to root: Entity) {
        var earthMat = PhysicallyBasedMaterial()
        earthMat.baseColor = .init(tint: UIColor(red: 0.24, green: 0.17, blue: 0.10, alpha: 1))
        earthMat.roughness = 1.0
        earthMat.metallic  = 0.0

        let disc = ModelEntity(mesh: .generatePlane(width: 0.18, depth: 0.18, cornerRadius: 0.09),
                               materials: [earthMat])
        disc.name = "earth-disc"
        disc.position = SIMD3<Float>(0, -0.055, 0)
        if #available(iOS 18.0, *) {
            disc.components.set(GroundingShadowComponent(castsShadow: true))
        }
        root.addChild(disc)

        for i in 0..<7 {
            let r = Float.random(in: 0.004...0.011)
            var pMat = PhysicallyBasedMaterial()
            pMat.baseColor = .init(tint: UIColor(
                red:   0.30 + CGFloat.random(in: 0...0.20),
                green: 0.24 + CGFloat.random(in: 0...0.12),
                blue:  0.18 + CGFloat.random(in: 0...0.08),
                alpha: 1))
            pMat.roughness = 0.92
            let pebble = ModelEntity(mesh: .generateSphere(radius: r), materials: [pMat])
            pebble.name = "earth-pebble-\(i)"
            let angle = Float(i) / 7.0 * Float.pi * 2 + Float.random(in: -0.3...0.3)
            let dist  = Float.random(in: 0.045...0.085)
            pebble.position = SIMD3<Float>(cos(angle) * dist,
                                           -0.056 + Float.random(in: 0...0.006),
                                           sin(angle) * dist)
            root.addChild(pebble)
        }
    }

    // MARK: - Crystal Helpers

    private static func attachCrystals(to root: Entity) {
        let positions = distributedSpherePoints(count: 12, radius: 0.10)
        for (i, pos) in positions.enumerated() {
            let size = Float.random(in: 0.010...0.018)
            var mat = PhysicallyBasedMaterial()
            mat.baseColor = .init(tint: UIColor(red: 0.75, green: 0.85, blue: 0.90, alpha: 1))
            mat.metallic  = 0.9
            mat.roughness = 0.08
            mat.emissiveColor = .init(color: .black)
            let crystal = ModelEntity(mesh: .generateSphere(radius: size), materials: [mat])
            crystal.position = pos
            crystal.name = "crystal-\(i)"
            root.addChild(crystal)
        }
    }

    private static func distributedSpherePoints(count: Int, radius: Float) -> [SIMD3<Float>] {
        var points: [SIMD3<Float>] = []
        let goldenAngle: Float = .pi * (3 - sqrtf(5))
        for i in 0..<count {
            let y = 1 - (Float(i) / Float(count - 1)) * 2
            let r = sqrtf(max(0, 1 - y * y))
            let theta = goldenAngle * Float(i)
            points.append(SIMD3<Float>(r * cosf(theta) * radius, y * radius, r * sinf(theta) * radius))
        }
        return points
    }

    // MARK: - Material Helpers

    private static func collectEntities(in entity: Entity,
                                        where predicate: (Entity) -> Bool) -> [Entity] {
        var result: [Entity] = []
        if predicate(entity) { result.append(entity) }
        for child in entity.children {
            result.append(contentsOf: collectEntities(in: child, where: predicate))
        }
        return result
    }

    /// Mutiert emissiveColor/emissiveIntensity über alle ModelComponents.
    /// Struct-Semantik: Component lesen, Materialien ändern, zurückschreiben.
    private static func applyEmissive(to entity: Entity, color: UIColor, intensity: Float) {
        if var model = entity.components[ModelComponent.self] {
            model.materials = model.materials.map { material in
                guard var pbm = material as? PhysicallyBasedMaterial else { return material }
                pbm.emissiveColor = PhysicallyBasedMaterial.EmissiveColor(color: color)
                pbm.emissiveIntensity = intensity
                return pbm
            }
            entity.components.set(model)
        }
        for child in entity.children {
            applyEmissive(to: child, color: color, intensity: intensity)
        }
    }
}
