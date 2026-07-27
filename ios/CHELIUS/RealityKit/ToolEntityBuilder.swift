import RealityKit
import UIKit

/// RealityKit-Port von ToolGeometryBuilder.
/// Baut die drei sammelbaren Werkzeuge: USDZ wenn vorhanden, sonst prozedural.
/// Struktur: root → { spinner (Idle-Y-Rotation) → visual, glowRing, pointLight }.
@MainActor
enum ToolEntityBuilder {

    // MARK: - Build

    static func build(kind: ToolKind) -> Entity {
        let root: Entity
        switch kind {
        case .notizbuch: root = buildNotizbuch()
        case .hammer:    root = buildHammer()
        case .lupe:      root = buildLupe()
        }
        root.name = "tool-\(kind.rawValue)"
        root.generateCollisionShapes(recursive: true)
        return root
    }

    // MARK: - Hammer

    private static func buildHammer() -> Entity {
        if let visual = loadUSDZ(named: "Hammer") {
            // Scale 0.18 — wie SceneKit-Original, gut sichtbar in AR
            visual.scale = SIMD3<Float>(repeating: 0.13)
            // eulerAngles (π/2, 0, π/2), SceneKit-Reihenfolge Z→Y→X:
            // X-Rotation legt den Hammer flach, Z-Rotation dreht den Stiel seitlich.
            visual.orientation = simd_quatf(angle: .pi / 2, axis: SIMD3<Float>(1, 0, 0))
                               * simd_quatf(angle: .pi / 2, axis: SIMD3<Float>(0, 0, 1))
            CheliusEntityBuilder.applyGroundingShadow(to: visual)
            return assemble(visual: visual, spinDuration: 5)
        }
        return assemble(visual: buildHammerProcedural(), spinDuration: 5)
    }

    private static func buildHammerProcedural() -> Entity {
        let root = Entity()

        let head = ModelEntity(
            mesh: .generateBox(width: 0.05, height: 0.04, depth: 0.03, cornerRadius: 0.003),
            materials: [steelMaterial()])
        head.position = [0, 0.05, 0]
        root.addChild(head)

        var faceMat = PhysicallyBasedMaterial()
        faceMat.baseColor = .init(tint: UIColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1))
        faceMat.metallic  = 0.95
        faceMat.roughness = 0.2
        let face = ModelEntity(
            mesh: .generateBox(width: 0.04, height: 0.002, depth: 0.03, cornerRadius: 0.001),
            materials: [faceMat])
        face.position = [0, 0.071, 0]
        root.addChild(face)

        // Pyramide gibt es in RealityKit nicht — Kegel als Spitzhacken-Spitze
        let pick = ModelEntity(mesh: .generateBox(width: 0.012, height: 0.025, depth: 0.012),
                               materials: [steelMaterial()])
        pick.position = [0, 0.05, 0]
        pick.orientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(0, 0, 1))
        root.addChild(pick)

        let handle = ModelEntity(mesh: .generateBox(width: 0.014, height: 0.14, depth: 0.014, cornerRadius: 0.0035),
                                 materials: [woodMaterial()])
        handle.position = [0, -0.03, 0]
        root.addChild(handle)

        applyShadow(root)
        return root
    }

    // MARK: - Lupe

    private static func buildLupe() -> Entity {
        // Beide Schreibweisen probieren: Lupe.usdz oder lupe.usdz
        let lupeName = usdzURL(named: "Lupe") != nil ? "Lupe" : "lupe"
        if let visual = loadUSDZ(named: lupeName) {
            visual.scale = SIMD3<Float>(repeating: 0.11)
            CheliusEntityBuilder.applyGroundingShadow(to: visual)
            return assemble(visual: visual, spinDuration: 5)
        }
        return assemble(visual: buildLupeProcedural(), spinDuration: 5)
    }

    private static func buildLupeProcedural() -> Entity {
        let root = Entity()

        // Ring-Rahmen — kein generateTorus auf iOS 17: dünner Messing-Zylinder
        // (radius 0.055 + pipe 0.007 ≈ 0.062 Außenradius, Höhe = Rohrdurchmesser)
        let ring = ModelEntity(mesh: .generatePlane(width: 0.124, depth: 0.124, cornerRadius: 0.062),
                               materials: [brassMaterial()])
        root.addChild(ring)

        // Linse — transparente Scheibe
        var lensMat = PhysicallyBasedMaterial()
        lensMat.baseColor = .init(tint: UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 1))
        lensMat.metallic  = 0.0
        lensMat.roughness = 0.0
        lensMat.blending  = .transparent(opacity: .init(floatLiteral: 0.35))
        lensMat.faceCulling = .none
        let lens = ModelEntity(mesh: .generatePlane(width: 0.104, depth: 0.104, cornerRadius: 0.052),
                               materials: [lensMat])
        root.addChild(lens)

        // Griff — Holz-Zylinder, 45° angewinkelt
        let handle = ModelEntity(mesh: .generateBox(width: 0.016, height: 0.10, depth: 0.016, cornerRadius: 0.004),
                                 materials: [woodMaterial()])
        handle.position = [0.075, -0.055, 0]
        handle.orientation = simd_quatf(angle: .pi / 4, axis: SIMD3<Float>(0, 0, 1))
        root.addChild(handle)

        applyShadow(root)
        return root
    }

    // MARK: - Notizbuch

    private static func buildNotizbuch() -> Entity {
        let root = Entity()

        // Cover — Leder-Box
        let cover = ModelEntity(
            mesh: .generateBox(width: 0.08, height: 0.11, depth: 0.015, cornerRadius: 0.004),
            materials: [leatherMaterial()])
        root.addChild(cover)

        // Seiten — etwas kleiner, Pergament
        let pages = ModelEntity(
            mesh: .generateBox(width: 0.074, height: 0.104, depth: 0.011, cornerRadius: 0.002),
            materials: [parchmentMaterial()])
        pages.position = [0.003, 0, 0.001]
        root.addChild(pages)

        // Buchrücken — dunkler Streifen links
        let spine = ModelEntity(
            mesh: .generateBox(width: 0.008, height: 0.11, depth: 0.016, cornerRadius: 0.002),
            materials: [leatherMaterial(darker: true)])
        spine.position = [-0.044, 0, 0]
        root.addChild(spine)

        // Messing-Ecken (4)
        for (x, y) in [(-1, 1), (1, 1), (-1, -1), (1, -1)] as [(Int, Int)] {
            let corner = ModelEntity(
                mesh: .generateBox(width: 0.008, height: 0.008, depth: 0.017, cornerRadius: 0.001),
                materials: [brassMaterial()])
            corner.position = [Float(x) * 0.036, Float(y) * 0.05, 0]
            root.addChild(corner)
        }

        applyShadow(root)
        return assemble(visual: root, spinDuration: 6)   // wie Original: 6 s Rotation
    }

    // MARK: - Assembly (Spinner + Glow-Ring + Licht)

    /// root → { spinner(visual), glowRing, pointLight }.
    /// Spinner bekommt die Idle-Y-Rotation, damit die Transform-Animation
    /// die statische Orientierung des Visuals nicht überschreibt
    /// (Container/Spinner-Pattern wie im SceneKit-Original).
    private static func assemble(visual: Entity, spinDuration: TimeInterval) -> Entity {
        let root = Entity()

        let spinner = Entity()
        spinner.name = "tool-spinner"
        spinner.addChild(visual)
        if let spin = spinAnimation(duration: spinDuration) {
            spinner.playAnimation(spin)
        }
        root.addChild(spinner)

        addGlowRing(to: root)
        // Bigger and darker than the glow ring underneath it (0.106 m
        // radius) — the old 0.09/0.25 shadow was smaller and fainter than
        // the ring, so the gold disc read as "floating on a glowing pad"
        // instead of "resting on the ground".
        CheliusEntityBuilder.addBlobShadow(to: root, radius: 0.13, opacity: 0.5)
        return root
    }

    /// 360°-Y-Rotation als Sequenz aus 3×120°-Segmenten.
    /// Quaternion-Interpolation nimmt immer den kürzesten Weg — ein einzelnes
    /// 0→360°-Segment würde gar nicht rotieren, daher die Drittelung.
    private static func spinAnimation(duration: TimeInterval) -> AnimationResource? {
        var segments: [AnimationResource] = []
        for i in 0..<3 {
            let fromAngle = Float(i) * (2 * .pi / 3)
            let toAngle   = Float(i + 1) * (2 * .pi / 3)
            let segment = FromToByAnimation<Transform>(
                name: "idle-spin-\(i)",
                from: Transform(rotation: simd_quatf(angle: fromAngle, axis: SIMD3<Float>(0, 1, 0))),
                to:   Transform(rotation: simd_quatf(angle: toAngle,   axis: SIMD3<Float>(0, 1, 0))),
                duration: duration / 3,
                timing: .linear,
                bindTarget: .transform)
            guard let resource = try? AnimationResource.generate(with: segment) else { return nil }
            segments.append(resource)
        }
        guard let sequence = try? AnimationResource.sequence(with: segments) else { return nil }
        return sequence.repeat()
    }

    // MARK: - Glow Ring + Point Light

    /// Flache Unlit-Scheibe am Boden + warmes Punktlicht (SCNLight-omni-Ersatz).
    /// Kein generateTorus (iOS 18) und kein OpacityComponent (iOS 18) —
    /// statt Opacity-Puls (0.3↔1.0) pulsiert die Scheibe dezent im Scale.
    private static func addGlowRing(to root: Entity) {
        let ringColor = UIColor(red: 0.95, green: 0.70, blue: 0.20, alpha: 1.0)
        var ringMat = UnlitMaterial(color: ringColor)
        // Was a near-opaque 0.212 m disc that read as "floating on a glow
        // pad" rather than "resting on the ground" — smaller and fainter
        // now that a real dark contact shadow (see assemble()) sits on top.
        ringMat.blending = .transparent(opacity: .init(floatLiteral: 0.4))

        let ring = ModelEntity(mesh: .generatePlane(width: 0.15, depth: 0.15, cornerRadius: 0.075),
                               materials: [ringMat])
        ring.name = "glow-ring"
        ring.position = [0, -0.005, 0]
        root.addChild(ring)

        if let pulse = ringPulseAnimation(translation: ring.position) {
            ring.playAnimation(pulse)
        }

        // Warmes Punktlicht — bewusst schwach, damit USDZ-Texturen nicht auswaschen
        var light = PointLightComponent()
        light.color = UIColor(red: 1.0, green: 0.80, blue: 0.40, alpha: 1.0)
        light.intensity = 400            // Lumen; entspricht dem dezenten SCNLight (80)
        light.attenuationRadius = 0.40
        let lightEntity = Entity()
        lightEntity.name = "glow-light"
        lightEntity.position = [0, 0.04, 0]
        lightEntity.components.set(light)
        root.addChild(lightEntity)
    }

    /// Scale-Puls 1.0 → 1.10 → 1.0, 1.4 s Periode (ersetzt den Opacity-Puls).
    private static func ringPulseAnimation(translation: SIMD3<Float>) -> AnimationResource? {
        let small = Transform(scale: SIMD3<Float>(repeating: 1.0), translation: translation)
        let big   = Transform(scale: SIMD3<Float>(repeating: 1.10), translation: translation)
        let up = FromToByAnimation<Transform>(name: "glow-up", from: small, to: big,
                                              duration: 0.7, timing: .easeInOut,
                                              bindTarget: .transform)
        let down = FromToByAnimation<Transform>(name: "glow-down", from: big, to: small,
                                                duration: 0.7, timing: .easeInOut,
                                                bindTarget: .transform)
        guard let upRes = try? AnimationResource.generate(with: up),
              let downRes = try? AnimationResource.generate(with: down),
              let sequence = try? AnimationResource.sequence(with: [upRes, downRes]) else {
            return nil
        }
        return sequence.repeat()
    }

    // MARK: - Materials (Farben wie SceneKit-Original)

    private static func brassMaterial() -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: UIColor(red: 0.78, green: 0.62, blue: 0.32, alpha: 1))
        m.metallic  = 0.8
        m.roughness = 0.3
        return m
    }

    private static func leatherMaterial(darker: Bool = false) -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: darker
            ? UIColor(red: 0.22, green: 0.14, blue: 0.08, alpha: 1)
            : UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1))
        m.roughness = 0.9
        m.metallic  = 0.0
        return m
    }

    private static func parchmentMaterial() -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: UIColor(red: 0.92, green: 0.87, blue: 0.76, alpha: 1))
        m.roughness = 0.95
        m.metallic  = 0.0
        return m
    }

    private static func woodMaterial() -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: UIColor(red: 0.45, green: 0.27, blue: 0.12, alpha: 1))
        m.roughness = 0.85
        m.metallic  = 0.0
        return m
    }

    private static func steelMaterial() -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: UIColor(red: 0.55, green: 0.55, blue: 0.58, alpha: 1))
        m.metallic  = 0.9
        m.roughness = 0.35
        return m
    }

    // MARK: - USDZ Loader

    private static func loadUSDZ(named name: String) -> Entity? {
        guard let url = usdzURL(named: name) else { return nil }
        return try? Entity.load(contentsOf: url)
    }

    private static func usdzURL(named name: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: "usdz") { return url }
        for sub in ["Models", "Resources/Models", "Carl Chelius", "Models/Carl Chelius"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "usdz", subdirectory: sub) {
                return url
            }
        }
        return nil
    }

    // MARK: - Helpers

    private static func applyShadow(_ entity: Entity) {
        CheliusEntityBuilder.applyGroundingShadow(to: entity)
    }
}
