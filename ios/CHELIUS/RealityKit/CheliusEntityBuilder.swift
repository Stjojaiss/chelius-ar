import RealityKit
import UIKit

/// RealityKit-Port von CheliusAvatarBuilder.
/// Lädt den Karl-Chelius-Avatar (Meshy-AI-USDZ) und stellt Animationsclips
/// als gecachte AnimationResources bereit. Fallback: prozeduraler Avatar.
@MainActor
enum CheliusEntityBuilder {

    // MARK: - Clip Names

    /// Priorität: Chat-Animation zuerst. Nur Clips aus dem Juli-Rig (avatar v2)
    /// verwenden — die alten USDZs (Walking, Discuss, Time_Traveling…) stammen
    /// von einem anderen Rig und retargeten nicht sauber.
    private static let baseCandidates = [
        "Meshy_AI_Animation_Stand_and_Chat",
        "Meshy_AI_Animation_Talk_with_Left_Hand_on_Hip"
    ]

    /// Alle bekannten Animationsclips (USDZ-Dateinamen ohne Extension).
    /// Juli-2026-Rig: gemeinsames Skelett, frei crossfadebar.
    static let allClipNames = [
        "Meshy_AI_Animation_Sleep_Normally",
        "Meshy_AI_Animation_Toss_and_Turn",
        "Meshy_AI_Animation_Wake_Up_and_Look_Up",
        "Meshy_AI_Animation_Look_Around_Dumbfounded",
        "Meshy_AI_Animation_Stand_Up3",
        "Meshy_AI_Animation_Stand_and_Chat",
        "Meshy_AI_Animation_Shrug",
        "Meshy_AI_Animation_Talk_with_Left_Hand_on_Hip",
        "Meshy_AI_Animation_Formal_Bow",
        "Meshy_AI_Animation_Breathing_Idle",
        "Meshy_AI_Animation_Looking_Down",
        "Meshy_AI_Animation_Heavy_Weapon_Swing",
        "Meshy_AI_Animation_Drunk_Idle"
    ]

    private static var clipCache: [String: AnimationResource] = [:]

    // MARK: - Build

    /// Basis-Avatar (Stand_and_Chat-USDZ), lebensgroß (Scale 1.0 wie im Original).
    /// Z-up (Meshy/USD) → Y-up-Korrektur: –90° um X; Foot-Lift via visualBounds,
    /// so dass die Füße auf y = 0 des Containers stehen.
    static func loadBase() -> Entity? {
        for name in baseCandidates {
            if let container = buildClipEntity(named: name) { return container }
        }
        return buildProceduralAvatar()
    }

    /// Loaded originals per clip — cloned on use so each swap gets a fresh
    /// tree with its own animation playback.
    private static var entityCache: [String: Entity] = [:]

    /// Zielgröße des Avatars in Metern: die *längste* Bounding-Box-Achse wird
    /// hierauf normalisiert. Pose-invariant (beim Menschen ≈ Körpergröße, egal
    /// ob stehend oder liegend) — so springt Chelius beim Clip-Swap nicht in der
    /// Größe UND der liegende Sleep-Clip wird nicht fälschlich auf Höhe skaliert.
    /// Caller (z. B. Companion) skalieren relativ dazu.
    private static let targetBodyLength: Float = 1.75

    /// `visualBounds()` on a skinned entity reports the BIND POSE (rig rest
    /// pose), not whichever animation frame is actually playing — true no
    /// matter when it's queried, even after `playAnimation()` starts. That
    /// made every prior bounds-based floor-snap wrong for non-standing
    /// clips (Sleep, Standing Up), since the bind pose's "feet" don't
    /// correspond to where the lying/crouching mesh actually sits.
    ///
    /// Ground truth instead (sampled directly from the source Mixamo FBX
    /// data in Blender, evaluated per-frame, not bind pose): every clip is
    /// already floor-referenced at local Z≈0 (Mixamo's own convention —
    /// "In Place" only strips XZ drift, vertical motion / floor contact is
    /// always baked correctly), and standing height measures ~1.70 m, close
    /// to `targetBodyLength`. So: trust the source data, don't re-measure
    /// bounds at runtime. Only a fixed uniform scale is applied, anchored at
    /// local origin (the object pivot IS the floor point in this rig), so
    /// scaling can't shift the floor.
    private static let fixedScale: Float = targetBodyLength / 1.70

    /// Builds a normalized avatar container for ONE animation clip, playing
    /// its own embedded skeletal animation. Cross-entity retargeting via
    /// AnimationResource reports success but renders nothing on these Meshy
    /// exports — so clip changes swap the whole entity instead (the outer
    /// holder keeps world position and yaw, exactly like the old SceneKit
    /// node-swap, which is why transitions cannot teleport).
    ///
    /// Jeder Clip-Export hat einen eigenen Pivot und teils eine leicht andere
    /// Export-Größe. Ohne konsequente Normalisierung springt Chelius beim
    /// Animationswechsel (mal größer/kleiner, mal links/rechts, mal schwebend).
    /// Deshalb: erst rotieren, dann auf feste Zielhöhe skalieren, dann X/Z UND
    /// Füße zentrieren — rotations-/skalierungsagnostisch, gegen den Container
    /// gemessen. So sind alle Clips deckungsgleich und Swaps nahtlos.
    /// Gemessene Abspieldauer je Clip (Sekunden), gefüllt beim ersten Build.
    /// Erlaubt es der Choreografie, die nächste Animation exakt beim Ende der
    /// aktuellen zu starten, statt mit geratenen Delays.
    private(set) static var clipDurations: [String: Double] = [:]

    /// Bekannte Abspieldauer eines Clips (Fallback 2.5 s, falls noch nie gebaut).
    static func duration(named name: String) -> Double {
        clipDurations[name] ?? 2.5
    }

    /// - Parameter loop: `true` für Idle/Talk-Clips (Dauerschleife), `false` für
    ///   einmalige Übergänge (Aufwachen, Aufstehen, Verbeugung) — die sollen NICHT
    ///   loopen, sonst springt Chelius zurück in die Startpose (liegt wieder hin).
    static func buildClipEntity(named name: String, loop: Bool = true) -> Entity? {
        var original = entityCache[name]
        if original == nil {
            guard let url = usdzURL(named: name),
                  let loaded = try? Entity.load(contentsOf: url) else { return nil }
            entityCache[name] = loaded
            original = loaded
        }
        guard let source = original else { return nil }
        let model = source.clone(recursive: true)

        let container = Entity()
        container.name = "chelius-avatar"
        container.addChild(model)

        // Re-exported (2. Runde) mit `convert_orientation=True` in Blenders
        // usd_export: die Datei ist jetzt selbst upAxis=Y mit einer
        // STATISCHEN Korrektur-Rotation auf dem Root-Xform (kein fragiles
        // time-sample-only Property mehr auf dem SkelRoot, das RealityKit
        // vermutlich falsch/gar nicht auswertete — das war der eigentliche
        // Grund fürs Schweben). RealityKit übernimmt diese Korrektur beim
        // Laden automatisch mit — hier NICHT nochmal rotieren, sonst
        // Doppel-Rotation. Nur fixer Scale, keine Positions-Korrektur: die
        // Mixamo-Quelldaten sind bereits boden- und ursprungsreferenziert.
        model.orientation = .init(angle: 0, axis: SIMD3<Float>(0, 1, 0))
        model.scale = SIMD3<Float>(repeating: fixedScale)
        model.position = .zero

        // Eingebettete Skelett-Animation abspielen. Idle/Talk loopt; Übergänge
        // spielen einmal und halten die Endpose (kein Zurückspringen).
        if let embedded = model.availableAnimations.first {
            let ctrl = model.playAnimation(loop ? embedded.repeat() : embedded,
                                           transitionDuration: 0.15,
                                           startsPaused: false)
            if ctrl.duration > 0.01 { clipDurations[name] = ctrl.duration }
        }

        applyGroundingShadow(to: model)
        container.generateCollisionShapes(recursive: true)
        return container
    }

    // MARK: - Animation Clips

    /// AnimationResource für einen Clip-Namen (USDZ-Dateiname ohne Extension).
    /// Lädt das Donor-USDZ, zieht availableAnimations.first, wendet .repeat() an
    /// und cacht das Ergebnis.
    static func clip(named name: String) -> AnimationResource? {
        if let cached = clipCache[name] { return cached }
        guard let url = usdzURL(named: name),
              let donor = try? Entity.load(contentsOf: url),
              let animation = donor.availableAnimations.first else { return nil }
        let looping = animation.repeat()
        clipCache[name] = looping
        return looping
    }

    /// Lädt alle bekannten Clips in den Cache (beim Session-Start aufrufen).
    /// Verteilt die Ladevorgänge über einzelne Runloop-Ticks, damit der
    /// Main-Thread (und damit die UI) zwischen den USDZ-Loads atmen kann —
    /// zehn synchrone Loads am Stück frieren den Screen mehrere Sekunden ein.
    static func preloadAllClips() {
        preload(remaining: allClipNames)
    }

    private static func preload(remaining: [String]) {
        guard let next = remaining.first else { return }
        // Warm the entity cache (originals only; clones happen on swap).
        if entityCache[next] == nil,
           let url = usdzURL(named: next),
           let loaded = try? Entity.load(contentsOf: url) {
            entityCache[next] = loaded
        }
        let rest = Array(remaining.dropFirst())
        guard !rest.isEmpty else { return }
        DispatchQueue.main.async {
            preload(remaining: rest)
        }
    }

    // MARK: - Bundle Lookup

    /// Clips liegen in Resources/Models/Carl Chelius/ — je nach Xcode-Einbindung
    /// flach im Bundle oder unter dem Ordnernamen. Beide Pfade probieren.
    private static func usdzURL(named name: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: "usdz") { return url }
        for sub in ["Carl Chelius", "Models/Carl Chelius", "Resources/Models/Carl Chelius"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "usdz", subdirectory: sub) {
                return url
            }
        }
        return nil
    }

    // MARK: - Procedural Fallback (Farben/Maße wie SceneKit-Original)

    private static let coatColor    = UIColor(red: 0.25, green: 0.20, blue: 0.15, alpha: 1)
    private static let skinColor    = UIColor(red: 0.87, green: 0.72, blue: 0.58, alpha: 1)
    private static let hatColor     = UIColor(red: 0.20, green: 0.15, blue: 0.10, alpha: 1)
    private static let trouserColor = UIColor(red: 0.18, green: 0.22, blue: 0.18, alpha: 1)
    private static let leatherColor = UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)

    private static func buildProceduralAvatar() -> Entity {
        let root = Entity()
        root.name = "chelius-avatar"

        func add(_ mesh: MeshResource, color: UIColor,
                 position: SIMD3<Float>, orientation: simd_quatf? = nil, name: String? = nil) {
            let entity = ModelEntity(mesh: mesh, materials: [pbm(color)])
            entity.position = position
            if let orientation { entity.orientation = orientation }
            if let name { entity.name = name }
            if #available(iOS 18.0, *) {
                entity.components.set(GroundingShadowComponent(castsShadow: true))
            }
            root.addChild(entity)
        }

        add(.generateBox(width: 0.12, height: 0.14, depth: 0.12, cornerRadius: 0.03), color: coatColor,
            position: [0, 0.07, 0], name: "torso")
        add(.generateSphere(radius: 0.05), color: skinColor,
            position: [0, 0.20, 0], name: "head")
        add(.generatePlane(width: 0.15, depth: 0.15, cornerRadius: 0.075), color: hatColor,
            position: [0, 0.253, 0])
        add(.generateBox(width: 0.08, height: 0.045, depth: 0.08, cornerRadius: 0.02), color: hatColor,
            position: [0, 0.278, 0])
        add(.generateBox(width: 0.036, height: 0.10, depth: 0.036, cornerRadius: 0.009), color: coatColor,
            position: [-0.08, 0.10, 0],
            orientation: simd_quatf(angle: .pi / 4, axis: [0, 0, 1]), name: "left-arm")
        add(.generateBox(width: 0.036, height: 0.10, depth: 0.036, cornerRadius: 0.009), color: coatColor,
            position: [0.08, 0.10, 0],
            orientation: simd_quatf(angle: -.pi / 4, axis: [0, 0, 1]), name: "right-arm")
        add(.generateBox(width: 0.04, height: 0.12, depth: 0.04, cornerRadius: 0.01), color: trouserColor,
            position: [-0.03, -0.06, 0])
        add(.generateBox(width: 0.04, height: 0.12, depth: 0.04, cornerRadius: 0.01), color: trouserColor,
            position: [0.03, -0.06, 0])
        add(.generateBox(width: 0.03, height: 0.04, depth: 0.008, cornerRadius: 0.002),
            color: leatherColor, position: [0.12, 0.07, 0.02])

        root.generateCollisionShapes(recursive: true)
        return root
    }

    private static func pbm(_ color: UIColor) -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: color)
        m.roughness = 0.8
        m.metallic  = 0.0
        return m
    }

    // MARK: - Shared Helper

    static func applyGroundingShadow(to entity: Entity) {
        if entity.components[ModelComponent.self] != nil {
            if #available(iOS 18.0, *) {
                entity.components.set(GroundingShadowComponent(castsShadow: true))
            }
        }
        for child in entity.children {
            applyGroundingShadow(to: child)
        }
    }

    /// A soft dark disc under the entity that reads as a definite contact
    /// shadow. Always on (not just pre-iOS-18): `GroundingShadowComponent`
    /// alone is a subtle, lighting-estimate-driven effect that often reads
    /// as barely-there in practice — this guarantees something visible
    /// grounds every AR object, stacked on top of the real component.
    ///
    /// `surface` picks the clearance the disc needs above the surface it
    /// sits on: `.floor` clears the LiDAR reconstruction noise band, while
    /// props resting on a virtual table need almost none (see `Surface`).
    static func addBlobShadow(to entity: Entity, radius: Float,
                              opacity: Float = 0.7,
                              surface: Surface = .floor) {
        guard entity.children.first(where: { $0.name == "blob-shadow" }) == nil else { return }

        var material = UnlitMaterial()
        if let texture = softShadowTexture(opacity: opacity) {
            material.color = .init(texture: .init(texture))
            material.blending = .transparent(opacity: .init(floatLiteral: 1.0))
        } else {
            material.color = .init(tint: .black)
            material.blending = .transparent(opacity: .init(floatLiteral: opacity))
        }
        // Plain square, no cornerRadius — the baked radial gradient already
        // fades to fully transparent well inside the plane's edge, so the
        // result reads as a soft round contact shadow, not a flat hard-edged
        // dark disc (which looked more like a sticker than a real shadow).
        let disc = ModelEntity(
            mesh: .generatePlane(width: radius * 2, depth: radius * 2),
            materials: [material])
        disc.name = "blob-shadow"
        // The disc has to sit under the object's *bottom*, not under its
        // origin. USDZ pivots sit wherever the exporter put them (usually
        // the mesh centre), and FieldStudyBuilder.place() then shifts the
        // entity so its bounds — not its origin — rest on the table. Pinning
        // the disc to a fixed local y therefore buried it inside the model:
        // every table prop's "shadow" was floating somewhere in the middle
        // of the hammer/lupe/notebook instead of lying on the table.
        let base = surface.usesBounds ? entity.visualBounds(relativeTo: entity).min.y : 0
        disc.position.y = base + surface.clearance
        entity.addChild(disc)
    }

    /// How much clearance a contact shadow needs above the surface below it.
    enum Surface {
        /// Real-world floor. LiDAR scene-reconstruction occlusion is on
        /// (ARSceneController), and a disc only 3 mm up sat right inside the
        /// floor mesh's reconstruction noise band (~5–8 mm), so it got
        /// occluded almost every time — which is why shadows read as "not
        /// there at all" on device. 2 cm clears that band with a comfortable
        /// margin: a shadow that is reliably visible but floats 2 cm beats
        /// one that is invisible half the time.
        case floor
        /// A virtual surface (the study table, the map). No reconstruction
        /// mesh is involved, so the disc can hug the surface the way a real
        /// contact shadow does — 2 cm here would visibly detach it.
        case virtualSurface
        /// Floor, for an entity whose origin already sits at its contact
        /// point. Used for the skinned avatar: `visualBounds()` on him
        /// reports the bind pose rather than the clip that is actually
        /// playing (see `fixedScale`), so deriving the base from bounds
        /// would drop his shadow wherever the T-pose happens to reach.
        case floorAtOrigin

        var clearance: Float {
            switch self {
            case .floor, .floorAtOrigin: return 0.02
            case .virtualSurface:        return 0.002
            }
        }

        var usesBounds: Bool { self != .floorAtOrigin }
    }

    /// Contact shadow sized from the entity's own footprint — the common case,
    /// where a hand-tuned radius is just a guess at the model's width.
    static func addAutoBlobShadow(to entity: Entity, opacity: Float = 0.5,
                                  surface: Surface = .floor) {
        let b = entity.visualBounds(relativeTo: entity)
        // Slightly wider than the footprint: a contact shadow that stops
        // exactly at the silhouette reads as a cut-out sticker.
        let radius = max(b.extents.x, b.extents.z) * 0.62
        guard radius > 0.001 else { return }
        addBlobShadow(to: entity, radius: radius, opacity: opacity, surface: surface)
    }

    /// Radial dark→transparent gradient baked into a small texture — a
    /// real soft-edged contact shadow instead of a uniform-opacity disc.
    private static var shadowTextureCache: [Int: TextureResource] = [:]

    private static func softShadowTexture(opacity: Float) -> TextureResource? {
        let key = Int((opacity * 100).rounded())
        if let cached = shadowTextureCache[key] { return cached }

        let size = 128
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: nil, width: size, height: size,
                                  bitsPerComponent: 8, bytesPerRow: 0,
                                  space: colorSpace,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }

        let colors = [UIColor(white: 0, alpha: CGFloat(opacity)).cgColor,
                      UIColor(white: 0, alpha: CGFloat(opacity * 0.4)).cgColor,
                      UIColor(white: 0, alpha: 0).cgColor] as CFArray
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors,
                                        locations: [0, 0.55, 1]) else { return nil }
        let center = CGPoint(x: size / 2, y: size / 2)
        ctx.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                               endCenter: center, endRadius: CGFloat(size / 2),
                               options: [])

        guard let cgImage = ctx.makeImage(),
              let texture = try? TextureResource.generate(from: cgImage, options: .init(semantic: .color))
        else { return nil }
        shadowTextureCache[key] = texture
        return texture
    }
}
