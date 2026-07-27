import ARKit
import RealityKit
import Combine
import UIKit

// MARK: - Mode

/// The active AR experience mode.  Each mode configures ARKit differently
/// and places different scene content.
enum ARSceneMode: Equatable {
    case cheliusMeeting
    case toolFinder(ToolKind)
    case stoneFinder
    case hammerMinigame
    case lupeMinigame
    case fieldStudy
    case mapReveal
}

// MARK: - Controller

/// Manages a shared RealityKit ARView across multiple AR experience modes.
/// Public API is kept identical to the former SceneKit implementation so
/// the SwiftUI views drive it unchanged.
@MainActor
final class ARSceneController: NSObject, ObservableObject {

    // MARK: Published state

    @Published private(set) var isTracking           = false
    @Published private(set) var hasFoundTarget       = false
    @Published private(set) var hammerHitCount       = 0
    @Published private(set) var stoneIsCracked       = false
    @Published private(set) var lupeZoomLevel        = 0.0    // 0…1
    @Published private(set) var lastPlacedPosition   = SIMD3<Float>(0, 0, 0)
    @Published private(set) var cheliusHasAppeared   = false
    /// Annotation key ("feldspar" …) of the last tapped field-study pin.
    @Published var selectedAnnotation: String?

    // MARK: Private

    private weak var arView: ARView?
    private var currentMode: ARSceneMode?
    private var placedAnchor: AnchorEntity?
    private var placedEntity: Entity?
    private var companionAnchor: AnchorEntity?
    private var isContentPlaced = false

    private var indicatorAnchor: AnchorEntity?
    private var indicatorRevealed = false
    /// The tool-finder search zone. Deliberately NOT a child of
    /// `indicatorAnchor`: that anchor is re-positioned every frame to follow
    /// the screen-centre raycast, which dragged the whole search zone around
    /// with the player's gaze — the one thing a "search *here*" marker must
    /// never do. It gets its own anchor, planted once at the first plane hit.
    private var searchGlowAnchor: AnchorEntity?
    private var lastIndicatorUpdate: TimeInterval = 0
    private var updateSubscription: Cancellable?

    // Auto-placement for tool finder mode
    private var autoPlaceStart: TimeInterval?
    private let autoPlaceDelay: TimeInterval = 10.0   // seconds after indicator appears

    // MARK: Lupe timing

    private var lupeSteadyStart: TimeInterval?
    /// Crystal reveal amount, trailing the raw zoom target (see `setManualLupeZoom`).
    private var smoothedLupeReveal: Double = 0
    private var lastLupeSmoothUpdate: TimeInterval?
    private let lupeDiscoveryThreshold = 0.8
    private let lupeDiscoveryDuration: TimeInterval = 3.0

    // Performance: throttle lupe state updates to ~20 fps
    private var lastLupeUpdate: TimeInterval = 0
    private let lupeUpdateInterval: TimeInterval = 0.05

    /// When true, lupeZoomLevel is driven by the UI slider; camera-distance calc is skipped.
    private var usingManualLupeZoom = false

    // MARK: Callbacks

    var onHammerSwing: (() -> Void)?
    var onLupeDiscovery: (() -> Void)?
    /// Called when the user taps the placed tool node in toolFinder mode.
    var onToolNodeTapped: (() -> Void)?

    /// Tests whether the tap hit a field-study annotation pin ("pin-<key>")
    /// or one of the tabletop props ("tool-<key>" — hammer, lupe, notebook,
    /// the wine bottle easter egg). Publishes the key via `selectedAnnotation`
    /// and returns `true` on hit.
    func tryAnnotationTap(at point: CGPoint, in view: ARView) -> Bool {
        guard currentMode == .fieldStudy, let hit = view.entity(at: point) else { return false }
        var entity: Entity? = hit
        while let e = entity {
            if e.name.hasPrefix("pin-") {
                let key = e.name
                    .replacingOccurrences(of: "pin-", with: "")
                    .replacingOccurrences(of: "-head", with: "")
                // Tapping the same pin/prop again closes its card instead of
                // just re-showing it — most obvious on the notebook, which
                // otherwise looked like tapping it did nothing.
                selectedAnnotation = (selectedAnnotation == key) ? nil : key
                HapticEngine.impact(.light)
                return true
            }
            if e.name.hasPrefix("tool-") {
                selectedAnnotation = (selectedAnnotation == e.name) ? nil : e.name
                HapticEngine.impact(.light)
                return true
            }
            entity = e.parent
        }
        return false
    }

    /// Tests whether the tap at `point` hit the placed tool entity (or any descendant).
    /// If so, fires `onToolNodeTapped` and returns `true`.
    func tryToolNodeTap(at point: CGPoint, in view: ARView) -> Bool {
        guard let placed = placedEntity, onToolNodeTapped != nil else { return false }
        guard let hit = view.entity(at: point) else { return false }
        var entity: Entity? = hit
        while let e = entity {
            if e === placed {
                onToolNodeTapped?()
                return true
            }
            entity = e.parent
        }
        return false
    }

    // MARK: - Chelius Animation

    /// Switches the Chelius avatar to a different animation clip by swapping
    /// the inner clip entity (add new first, then remove old — no flash).
    /// The outer holder keeps world position and yaw, so no teleporting.
    /// (AnimationResource retargeting reports success on these Meshy exports
    /// but visibly plays nothing — hence the entity swap.)
    /// - Parameter loop: `false` für einmalige Übergänge (Aufstehen etc.).
    /// - Returns: gemessene Länge des neuen Clips in Sekunden — die Meeting-View
    ///   kettet damit die nächste Animation exakt ans Ende der aktuellen.
    @discardableResult
    func transitionCheliusAnimation(to animationName: String, loop: Bool = true) -> Double {
        guard currentMode == .cheliusMeeting,
              let holder = placedEntity,
              let fresh = CheliusEntityBuilder.buildClipEntity(named: animationName, loop: loop) else { return 0 }
        let old = holder.children.map { $0 }
        holder.addChild(fresh)
        old.forEach { $0.removeFromParent() }
        return CheliusEntityBuilder.duration(named: animationName)
    }

    // MARK: - Session Management

    func startSession(for arView: ARView, mode: ARSceneMode) {
        self.arView = arView
        self.currentMode = mode
        isContentPlaced = false
        hasFoundTarget = false
        hammerHitCount = 0
        stoneIsCracked = false
        lupeZoomLevel = 0
        lupeSteadyStart = nil
        lastLupeUpdate = 0
        indicatorRevealed = false
        lastIndicatorUpdate = 0
        usingManualLupeZoom = false

        companionAnchor?.removeFromParent()
        companionAnchor = nil
        cheliusHasAppeared = false

        searchGlowAnchor?.removeFromParent()
        searchGlowAnchor = nil

        // Warm the clip cache in the background of the runloop — one USDZ per
        // tick, starting after the session is up. Transitions that arrive
        // earlier fall back to lazy loading in clip(named:).
        if mode == .cheliusMeeting {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                CheliusEntityBuilder.preloadAllClips()
            }
        }

        // ── Rendering & lighting ─────────────────────────────────────────
        // RealityKit drives lighting from ARKit's environment probes; we only
        // add grounding shadows per entity (GroundingShadowComponent).
        arView.renderOptions.remove(.disableGroundingShadows)
        arView.automaticallyConfigureSession = false

        // ── Placement indicator ──────────────────────────────────────────
        let indicator = Self.makeIndicatorEntity(mode: mode)
        let indicatorAnchor = AnchorEntity(world: .zero)
        indicator.name = "placement-indicator"
        indicatorAnchor.addChild(indicator)
        arView.scene.addAnchor(indicatorAnchor)
        self.indicatorAnchor = indicatorAnchor
        indicator.isEnabled = false   // revealed on first plane hit

        // ── Frame update loop ────────────────────────────────────────────
        updateSubscription = arView.scene.subscribe(to: SceneEvents.Update.self) { [weak self] _ in
            Task { @MainActor in
                self?.handleFrameUpdate()
            }
        }

        // ── AR session ──────────────────────────────────────────────────
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.environmentTexturing = .automatic
        config.worldAlignment = .gravityAndHeading

        // Occlusion: virtual content hides behind real people (A12+) and,
        // with LiDAR, behind real-world geometry like the Felsenmeer boulders.
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            config.frameSemantics.insert(.personSegmentationWithDepth)
        }
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            config.sceneReconstruction = .mesh
            arView.environment.sceneUnderstanding.options.insert(.occlusion)
            arView.environment.sceneUnderstanding.options.insert(.receivesLighting)
        }

        arView.session.delegate = self
        arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
    }

    func stopSession() {
        updateSubscription?.cancel()
        updateSubscription = nil
        searchGlowAnchor?.removeFromParent()
        searchGlowAnchor = nil
        arView?.session.pause()
        isTracking = false
    }

    // MARK: - Content Placement

    /// Places content at a specific world position (used for auto-placement).
    func placeObjectAtPosition(_ position: SIMD3<Float>) {
        guard !isContentPlaced, let arView, let mode = currentMode else { return }

        var placedPos = position
        // Chelius kept spawning right where the indicator happened to
        // land — often just a step away, which read as "too close/
        // intimidating" for how big he is. Push the point out to a
        // minimum horizontal distance from the camera along the same
        // direction so there's an actual few steps to take.
        if mode == .cheliusMeeting {
            let camPos = arView.cameraTransform.translation
            let dx = placedPos.x - camPos.x
            let dz = placedPos.z - camPos.z
            let horizDist = sqrt(dx * dx + dz * dz)
            let minDistance: Float = 4.0
            if horizDist > 0.01, horizDist < minDistance {
                let scale = minDistance / horizDist
                placedPos.x = camPos.x + dx * scale
                placedPos.z = camPos.z + dz * scale
            }
        }

        // Keep the tool inside its own search zone. The zone is planted once
        // and stays there while the reticle keeps following the gaze, so by
        // auto-place time the reticle can easily have wandered outside it —
        // and a tool that spawns outside the glowing "search here" patch
        // makes the patch a lie.
        if case .toolFinder = mode, let zone = searchGlowAnchor {
            let centre = zone.position(relativeTo: nil)
            let dx = placedPos.x - centre.x
            let dz = placedPos.z - centre.z
            let dist = sqrt(dx * dx + dz * dz)
            let maxRadius: Float = 1.4      // zone is 3.6 m across; stay well inside the faded rim
            if dist > maxRadius {
                let scale = maxRadius / dist
                placedPos.x = centre.x + dx * scale
                placedPos.z = centre.z + dz * scale
                placedPos.y = centre.y
            }
        }

        var placementY = placedPos.y
        if case .toolFinder = mode { placementY += 0.08 }
        let anchorPos = SIMD3<Float>(placedPos.x, placementY, placedPos.z)

        let anchor = AnchorEntity(world: anchorPos)
        let entity = makeContentEntity(for: mode)
        anchor.addChild(entity)

        // Shadows, three layers deep, because each one alone has a hole:
        // GroundingShadowComponent per ModelEntity (soft, follows the ARKit
        // light estimate), a directional key light with a shadow map so
        // objects actually cast onto each other and onto the floor, and an
        // invisible shadow-catcher plane for those cast shadows to land on.
        // The blob discs below stay as the guaranteed-visible floor.
        Self.applyGroundingShadows(to: entity)
        Self.addKeyLight(to: anchor)
        Self.addShadowCatcher(to: anchor)

        if mode == .cheliusMeeting {
            faceCamera(entity, at: anchorPos, in: arView)
            // Belt-and-suspenders: an explicit blob shadow under Chelius so
            // he always reads as grounded even where the real-time
            // GroundingShadowComponent estimate is faint (no-op on iOS 18+
            // once he's correctly floor-placed, since that's already visible there).
            CheliusEntityBuilder.addBlobShadow(to: entity, radius: 0.36, opacity: 0.85,
                                               surface: .floorAtOrigin)
        }

        // fieldStudy/mapReveal build a whole composed scene (table + stone/map
        // + tools + Chelius) at fixed local offsets — with no facing
        // correction the table's raw mesh orientation decided which way it
        // faced, so it could spawn sideways or back-to-the-user depending on
        // where you were standing. Face the whole ensemble at the camera
        // once, same as Chelius above, so the desk always presents itself.
        if mode == .fieldStudy || mode == .mapReveal {
            faceCamera(entity, at: anchorPos, in: arView)
        }

        // Snap the visual bounds onto the floor — USDZ pivots vary per export
        // and left content hovering above the ground. Skipped for
        // cheliusMeeting: `visualBounds()` on the skinned avatar reports the
        // bind pose, not the actually playing clip, so this would shove him
        // back off the floor — CheliusEntityBuilder already places him
        // correctly using the source data's own (verified) floor reference.
        switch mode {
        case .stoneFinder, .hammerMinigame, .lupeMinigame:
            let bounds = entity.visualBounds(relativeTo: anchor)
            entity.position.y -= bounds.min.y
        default:
            break
        }

        // Scale pop-in instead of opacity fade (OpacityComponent needs iOS 18).
        let finalScale = entity.scale
        entity.scale = finalScale * 0.01
        arView.scene.addAnchor(anchor)
        var pop = Transform(scale: finalScale, rotation: entity.orientation, translation: entity.position)
        entity.move(to: pop, relativeTo: entity.parent, duration: 0.45, timingFunction: .easeOut)
        _ = pop

        placedAnchor = anchor
        placedEntity = entity
        lastPlacedPosition = position
        isContentPlaced = true
        hasFoundTarget = true
        animateIndicatorAway()
    }

    func placeObject(at point: CGPoint) {
        // Chelius no longer places on tap — only the timed auto-place in
        // handleFrameUpdate (find an open space, wait ~10s).
        guard !isContentPlaced, let arView, currentMode != .cheliusMeeting else { return }

        guard let query = arView.makeRaycastQuery(from: point,
                                                  allowing: .estimatedPlane,
                                                  alignment: .horizontal),
              let result = arView.session.raycast(query).first else { return }

        let col = result.worldTransform.columns.3
        placeObjectAtPosition(SIMD3<Float>(col.x, col.y, col.z))
    }

    /// Rotates an entity around Y so it faces the camera.
    private func faceCamera(_ entity: Entity, at position: SIMD3<Float>, in arView: ARView) {
        let camPos = arView.cameraTransform.translation
        let dx = camPos.x - position.x
        let dz = camPos.z - position.z
        let yaw = atan2f(dx, dz)
        entity.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0]) * entity.orientation
    }

    /// Whether the camera is currently pointed roughly at the crystal
    /// patch on the stone (~28° cone — generous, since this is a handheld
    /// digital zoom, not a true narrow optical lens). Gates crystal reveal
    /// so searching actually requires aiming, not just holding the zoom
    /// slider up while pointed anywhere.
    private func isAimedAtCrystals() -> Bool {
        guard let arView, let stone = placedEntity,
              let clusterWorld = StoneEntityBuilder.crystalClusterWorldCenter(in: stone) else {
            return true   // fail open — don't block the minigame on a lookup miss
        }
        let camTransform = arView.cameraTransform
        let camPos = camTransform.translation
        let camForward = camTransform.rotation.act(SIMD3<Float>(0, 0, -1))
        let toCluster = clusterWorld - camPos
        guard simd_length(toCluster) > 0.001 else { return true }
        let dot = simd_dot(simd_normalize(camForward), simd_normalize(toCluster))
        let angleDeg = acos(max(-1, min(1, dot))) * 180 / .pi
        return angleDeg < 28
    }

    // MARK: - Mode Transition

    /// Switches from hammer minigame to lupe minigame without resetting the scene.
    func switchToLupeMode() {
        guard currentMode == .hammerMinigame else { return }
        currentMode = .lupeMinigame
        lupeZoomLevel = 0
        lupeSteadyStart = nil
        lastLupeUpdate = 0
        usingManualLupeZoom = false
        smoothedLupeReveal = 0
        lastLupeSmoothUpdate = nil
        StoneEntityBuilder.resetCrystalTracking()
    }

    /// Drives zoom from the UI slider instead of camera distance.
    /// RealityKit has no adjustable camera FOV — magnification is applied as a
    /// digital zoom (scaleEffect) by the hosting SwiftUI view via `lupeZoomLevel`.
    func setManualLupeZoom(_ zoom: Double) {
        guard currentMode == .lupeMinigame else { return }
        usingManualLupeZoom = true
        lupeZoomLevel = zoom

        // Crystals resolve into view over ~3 s of HELD zoom rather than
        // snapping in the instant the slider crosses a value — sliding to
        // max and back read as "they just appear", not searching. Reveal
        // trails the target zoom at a fixed rate (faster to fall back out
        // than to bloom in, like refocusing a lens).
        let now = CACurrentMediaTime()
        let dt = lastLupeSmoothUpdate.map { now - $0 } ?? 0
        lastLupeSmoothUpdate = now
        let riseStep = 0.35 * min(dt, 0.5)
        let fallStep = 0.55 * min(dt, 0.5)
        // Reveal only climbs while the camera is actually pointed at the
        // crystal patch — previously it rose from zoom alone, so crystals
        // "were found" no matter where the phone pointed. Not aimed = the
        // target collapses to 0, same falling speed as looking away.
        let target = isAimedAtCrystals() ? zoom : 0.0
        if smoothedLupeReveal < target {
            smoothedLupeReveal = min(target, smoothedLupeReveal + riseStep)
        } else {
            smoothedLupeReveal = max(target, smoothedLupeReveal - fallStep)
        }

        if let stone = placedEntity {
            StoneEntityBuilder.setCrystalSparkle(on: stone, intensity: smoothedLupeReveal)
        }
        if smoothedLupeReveal >= lupeDiscoveryThreshold {
            if lupeSteadyStart == nil { lupeSteadyStart = now }
            else if now - lupeSteadyStart! >= lupeDiscoveryDuration {
                lupeSteadyStart = nil
                onLupeDiscovery?()
            }
        } else {
            lupeSteadyStart = nil
        }
    }

    /// Kept for API compatibility — FOV is no longer camera-driven.
    func resetCameraFOV() {}

    // MARK: - Chelius Companion (Tool Finder)

    /// Spawns the Chelius avatar near a found tool, facing the camera.
    /// Anchored to a fixed world position, so clip root-motion can never
    /// drag him away (the old SCNTransformConstraint is obsolete).
    func spawnCheliusCompanion() {
        guard companionAnchor == nil, let arView else { return }
        let toolPos = lastPlacedPosition

        // Perpendicular offset: 1.8 m to the camera's right of the tool
        let camPos = arView.cameraTransform.translation
        let dirX = camPos.x - toolPos.x
        let dirZ = camPos.z - toolPos.z
        let len = sqrt(dirX * dirX + dirZ * dirZ)
        let perpX = len > 0.001 ? (-dirZ / len * 1.8) : 1.8
        let perpZ = len > 0.001 ? ( dirX / len * 1.8) : 0.0
        let cheliusPos = SIMD3<Float>(toolPos.x + perpX, toolPos.y, toolPos.z + perpZ)

        // Calm breathing idle — he's standing by, not mid-conversation.
        guard let chelius = CheliusEntityBuilder.buildClipEntity(named: "Meshy_AI_Animation_Breathing_Idle")
            ?? CheliusEntityBuilder.loadBase() else { return }
        // No extra shrink — CheliusEntityBuilder already scales him to
        // fixedScale (real body height). Shrinking him here made him
        // visibly smaller as the companion than everywhere else he spawns.

        let anchor = AnchorEntity(world: cheliusPos)
        anchor.addChild(chelius)
        faceCamera(chelius, at: cheliusPos, in: arView)
        Self.applyGroundingShadows(to: chelius)
        CheliusEntityBuilder.addBlobShadow(to: anchor, radius: 0.34, opacity: 0.85,
                                           surface: .floorAtOrigin)
        // No bounds-based floor snap — see CheliusEntityBuilder.fixedScale doc:
        // visualBounds() on this skinned entity reports bind pose, not the
        // playing clip, and shoves the avatar off its (already correct) floor.

        // Scale pop-in
        let finalScale = chelius.scale
        chelius.scale = finalScale * 0.01
        arView.scene.addAnchor(anchor)
        chelius.move(to: Transform(scale: finalScale,
                                   rotation: chelius.orientation,
                                   translation: chelius.position),
                     relativeTo: chelius.parent, duration: 0.7, timingFunction: .easeOut)

        companionAnchor = anchor
        cheliusHasAppeared = true
    }

    // MARK: - Hammer Integration

    func registerHammerHit() {
        guard currentMode == .hammerMinigame, !stoneIsCracked else { return }

        hammerHitCount += 1
        let progress = Double(hammerHitCount) / 5.0

        if let stone = placedEntity {
            StoneEntityBuilder.applyCrack(to: stone, progress: progress)
        }
        onHammerSwing?()

        if hammerHitCount >= 5 {
            stoneIsCracked = true
            if let stone = placedEntity {
                StoneEntityBuilder.swapToBroken(in: stone)
            }
        }
    }

    // MARK: - Private: Content Factories

    private func makeContentEntity(for mode: ARSceneMode) -> Entity {
        switch mode {
        case .cheliusMeeting:
            // Chelius is discovered asleep on the ground; the meeting view
            // drives the wake-up chain (toss → wake → look around → stand up).
            // Holder keeps position/yaw; the inner clip entity gets swapped
            // per animation step.
            let holder = Entity()
            holder.name = "chelius-holder"
            let sleeping = CheliusEntityBuilder.buildClipEntity(named: "Meshy_AI_Animation_Sleep_Normally")
                ?? CheliusEntityBuilder.loadBase()
                ?? Entity()
            holder.addChild(sleeping)
            return holder

        case .toolFinder(let kind):
            return ToolEntityBuilder.build(kind: kind)

        case .stoneFinder, .hammerMinigame:
            return StoneEntityBuilder.buildMelaquarzdiorit()

        case .lupeMinigame:
            // Standalone lupe (resume-from-progress): crystal-detail model directly
            return StoneEntityBuilder.buildCrystalStone()

        case .fieldStudy:
            return FieldStudyBuilder.build()

        case .mapReveal:
            return MapEntityBuilder.build()
        }
    }

    // MARK: - Frame Update

    private func handleFrameUpdate() {
        let time = CACurrentMediaTime()

        // ── Placement indicator tracking (~30 fps) ────────────────────────
        if !isContentPlaced,
           let indicatorAnchor,
           let arView,
           time - lastIndicatorUpdate >= 0.033 {
            lastIndicatorUpdate = time
            let center = CGPoint(x: arView.bounds.midX, y: arView.bounds.midY)
            if let query = arView.makeRaycastQuery(from: center,
                                                   allowing: .estimatedPlane,
                                                   alignment: .horizontal),
               let result = arView.session.raycast(query).first {
                let col = result.worldTransform.columns.3
                indicatorAnchor.setPosition(SIMD3<Float>(col.x, col.y + 0.001, col.z),
                                            relativeTo: nil)
                if !indicatorRevealed {
                    indicatorRevealed = true
                    autoPlaceStart = nil
                    indicatorAnchor.children.forEach { $0.isEnabled = true }
                    // Plant the tool-finder search zone right here, once. From
                    // now on the ring keeps tracking the gaze but the zone is
                    // a fixed place in the room you can walk around and search.
                    if case .toolFinder = currentMode {
                        let glowAnchor = AnchorEntity(world: SIMD3<Float>(col.x, col.y, col.z))
                        glowAnchor.addChild(Self.makeSearchAreaGlow())
                        arView.scene.addAnchor(glowAnchor)
                        searchGlowAnchor = glowAnchor
                    }
                }

                // Auto-place: everything waits after the indicator appears —
                // no more tap-to-place, just find an open space and wait for
                // it to appear, so it reads as discovering it rather than
                // instant spawn. Chelius's first appearance is a shorter 5 s
                // (he's the very first thing the player sees — 10 s of empty
                // waiting up front read as broken); tools/stone/map keep the
                // slower 10 s.
                let shouldAutoPlace: Bool
                switch currentMode {
                case .toolFinder, .hammerMinigame, .fieldStudy, .mapReveal, .cheliusMeeting:
                    shouldAutoPlace = true
                default:
                    shouldAutoPlace = false
                }
                let delay: TimeInterval = currentMode == .cheliusMeeting ? 5.0 : autoPlaceDelay
                if shouldAutoPlace {
                    if autoPlaceStart == nil { autoPlaceStart = time }
                    else if time - autoPlaceStart! >= delay {
                        autoPlaceStart = nil
                        let p = indicatorAnchor.position(relativeTo: nil)
                        placeObjectAtPosition(p)
                    }
                }
            }
        }

        // ── Lupe zoom from camera distance (unless slider drives it) ─────
        guard currentMode == .lupeMinigame,
              !usingManualLupeZoom,
              let stone = placedEntity,
              let arView else { return }

        guard time - lastLupeUpdate >= lupeUpdateInterval else { return }
        lastLupeUpdate = time

        let dist = simd_distance(arView.cameraTransform.translation,
                                 stone.position(relativeTo: nil))
        let rawZoom = Double(max(0, min(1, (0.8 - dist) / 0.7)))
        let zoom = isAimedAtCrystals() ? rawZoom : 0.0

        lupeZoomLevel = zoom
        StoneEntityBuilder.setCrystalSparkle(on: stone, intensity: zoom)

        if zoom >= lupeDiscoveryThreshold {
            if lupeSteadyStart == nil { lupeSteadyStart = time }
            else if time - lupeSteadyStart! >= lupeDiscoveryDuration {
                lupeSteadyStart = nil
                onLupeDiscovery?()
            }
        } else {
            lupeSteadyStart = nil
        }
    }

    // MARK: - Shadows

    /// Applies RealityKit's native soft grounding shadow to every ModelEntity
    /// in the tree (setting it on a parent container has no effect). Renders
    /// a realistic contact shadow that follows ARKit's light estimation —
    /// no artificial light circle on the floor.
    static func applyGroundingShadows(to entity: Entity) {
        if #available(iOS 18.0, *) {
            if entity.components.has(ModelComponent.self) {
                entity.components.set(GroundingShadowComponent(castsShadow: true))
            }
            for child in entity.children {
                applyGroundingShadows(to: child)
            }
        }
    }

    /// A key light with a shadow map, parented to the placed anchor.
    ///
    /// `GroundingShadowComponent` and the ARKit environment probe together
    /// only ever produced ambient image-based lighting: soft, directionless,
    /// and with no shadow map behind it, so nothing in the scene actually
    /// cast a shadow onto anything else — the tools on the study table were
    /// the clearest tell, sitting on the wood with no contact at all. A real
    /// directional light fixes that: Chelius casts onto the ground, the props
    /// cast onto the table, and the whole ensemble stops looking pasted on.
    ///
    /// Angled down and slightly off-axis (afternoon sun over the shoulder)
    /// rather than straight down, because a top-down light puts every shadow
    /// directly under its object where the camera never sees it.
    static func addKeyLight(to anchor: Entity) {
        let light = DirectionalLight()
        light.light.intensity = 2200            // reads next to the ARKit probe without blowing out the props
        light.light.color = UIColor(red: 1.0, green: 0.96, blue: 0.88, alpha: 1.0)
        light.light.isRealWorldProxy = false
        light.shadow = DirectionalLightComponent.Shadow(
            maximumDistance: 6.0,               // covers the table ensemble and Chelius at spawn distance
            depthBias: 1.5)                     // keeps the props from shadow-acneing on the table top
        // Pitch down ~55°, then swing ~35° around Y so the shadows fall to the
        // side of each object and stay visible from where the player stands.
        light.orientation = simd_quatf(angle: -.pi * 0.31, axis: [1, 0, 0])
                          * simd_quatf(angle:  .pi * 0.19, axis: [0, 1, 0])
        light.position = SIMD3<Float>(0, 2.5, 0)
        light.name = "key-light"
        anchor.addChild(light)
    }

    /// An invisible plane at the anchor's ground level that catches the key
    /// light's shadows. `OcclusionMaterial` renders nothing itself but does
    /// receive shadows, so Chelius and the table land a real cast shadow on
    /// the actual floor instead of only the painted-on blob disc.
    static func addShadowCatcher(to anchor: Entity, size: Float = 4.0) {
        let catcher = ModelEntity(mesh: .generatePlane(width: size, depth: size),
                                  materials: [OcclusionMaterial()])
        catcher.name = "shadow-catcher"
        // Just below the anchor plane: at exactly 0 it z-fights with the
        // props that FieldStudyBuilder.place() rests at y == 0.
        catcher.position.y = -0.005
        anchor.addChild(catcher)
    }

    // MARK: - Placement Indicator

    /// Brass tick-ring indicator: 8 small brass ticks arranged in a circle
    /// (ring look without generateCylinder/Torus, which need iOS 18), a small
    /// spinning brass disk in the middle, and a gentle scale pulse on the whole
    /// indicator. iOS-17 APIs only: generateBox/generatePlane, UnlitMaterial,
    /// FromToByAnimation + .sequence/.repeat.
    private static func makeIndicatorEntity(mode: ARSceneMode) -> Entity {
        let root = Entity()

        // Pulsing container — the repeating scale animation lives on this
        // child so it never fights the move(to:) used in animateIndicatorAway.
        let pulse = Entity()
        root.addChild(pulse)

        // Tool-finder search area: user-testing showed people couldn't tell
        // roughly where to look for the hammer/lupe — a tiny ring alone read
        // as invisible from a few steps away. Add a much bigger, softly
        // glowing ground patch under the ring so there's an actual "search
        // here" zone, not just a pinpoint.
        // (The search zone itself is planted separately — see
        // `searchGlowAnchor` — so it stays put instead of following the gaze.)

        func brassMaterial(alpha: CGFloat) -> UnlitMaterial {
            var mat = UnlitMaterial(color: UIColor(red: 0.88, green: 0.72, blue: 0.42,
                                                   alpha: alpha))
            mat.blending = .transparent(opacity: .init(floatLiteral: Float(alpha)))
            return mat
        }

        // ── Outer ring: 8 thin brass ticks on a 12 cm radius circle ──────
        let tickRadius: Float = 0.12
        let tickMesh = MeshResource.generateBox(width: 0.024,   // radial length
                                                height: 0.002,
                                                depth: 0.007,   // tangential width
                                                cornerRadius: 0.001)
        let tickMat = brassMaterial(alpha: 0.75)
        for i in 0..<8 {
            let angle = Float(i) * (.pi / 4)
            let tick = ModelEntity(mesh: tickMesh, materials: [tickMat])
            tick.position = SIMD3<Float>(cos(angle) * tickRadius, 0.001,
                                         sin(angle) * tickRadius)
            // Align the tick's long (radial) axis with the circle's radius.
            tick.orientation = simd_quatf(angle: -angle, axis: [0, 1, 0])
            pulse.addChild(tick)
        }

        // ── Inner spinning disk (rounded plane renders as a flat circle) ──
        let innerRadius: Float = 0.055
        let innerMesh = MeshResource.generatePlane(width: innerRadius * 2,
                                                   depth: innerRadius * 2,
                                                   cornerRadius: innerRadius)
        let inner = ModelEntity(mesh: innerMesh, materials: [brassMaterial(alpha: 0.95)])
        inner.position.y = 0.001
        pulse.addChild(inner)

        // ── Gentle scale pulse on the whole indicator: 1.0 → 1.06 → 1.0 ──
        let pulseUp = try? AnimationResource.generate(with: FromToByAnimation<Transform>(
            from: Transform(scale: SIMD3<Float>(repeating: 1.0)),
            to:   Transform(scale: SIMD3<Float>(repeating: 1.06)),
            duration: 0.8,
            timing: .easeInOut,
            bindTarget: .transform
        ))
        let pulseDown = try? AnimationResource.generate(with: FromToByAnimation<Transform>(
            from: Transform(scale: SIMD3<Float>(repeating: 1.06)),
            to:   Transform(scale: SIMD3<Float>(repeating: 1.0)),
            duration: 0.8,
            timing: .easeInOut,
            bindTarget: .transform
        ))
        if let up = pulseUp, let down = pulseDown,
           let pulseAnim = try? AnimationResource.sequence(with: [up, down]).repeat() {
            pulse.playAnimation(pulseAnim)
        }

        // Spin the inner ring: 3×120° segments so quaternion interpolation
        // can't take shortcuts; sequenced and repeated forever.
        if let spin = try? AnimationResource.sequence(with: (0..<3).map { i in
            let from = simd_quatf(angle: Float(i) * 2 * .pi / 3, axis: [0, 1, 0])
            let to   = simd_quatf(angle: Float(i + 1) * 2 * .pi / 3, axis: [0, 1, 0])
            return try! AnimationResource.generate(with: FromToByAnimation<Transform>(
                from: Transform(rotation: from, translation: [0, 0.001, 0]),
                to:   Transform(rotation: to,   translation: [0, 0.001, 0]),
                duration: 2.5 / 3,
                bindTarget: .transform
            ))
        }).repeat() {
            inner.playAnimation(spin)
        }

        return root
    }

    /// Glowing ground-grid mesh (~10 m², ~3.6 m across) for the tool-finder
    /// search phase — user testing showed even a bumped-up 50 cm glow patch
    /// still read as "a dot" from a few steps away outdoors. This is a whole
    /// scan-zone: a hologram-style grid texture (drawn once via
    /// UIGraphicsImageRenderer, radially faded at the edges so it doesn't
    /// look like a hard-edged tile) plus a warm point light. Pulses slowly.
    private static func makeSearchAreaGlow() -> Entity {
        let glow = Entity()
        glow.name = "search-area-glow"

        let diameter: Float = 3.6   // ≈ 10.2 m² circular search zone
        // Unlit, not PBR. As a PhysicallyBasedMaterial the zone was lit by
        // the scene like any other surface, so in a dim room — or under the
        // forest canopy this is actually used in — it came out muddy and dark
        // instead of glowing, and the emissive pass alone couldn't carry it.
        // UnlitMaterial ignores scene lighting entirely: the grid renders at
        // full brightness wherever the player is standing.
        var mat = UnlitMaterial()
        if #available(iOS 18.0, *) { mat.faceCulling = .none }
        if let tex = Self.searchGridTexture {
            mat.color = .init(tint: UIColor(red: 1.0, green: 0.88, blue: 0.60, alpha: 1.0),
                              texture: .init(tex))
        } else {
            mat.color = .init(tint: UIColor(red: 1.0, green: 0.86, blue: 0.52, alpha: 0.45))
        }
        mat.blending = .transparent(opacity: .init(floatLiteral: 1.0))

        let grid = ModelEntity(
            mesh: .generatePlane(width: diameter, depth: diameter, cornerRadius: diameter / 2),
            materials: [mat])
        grid.position.y = -0.001
        glow.addChild(grid)

        var light = PointLightComponent()
        light.color = UIColor(red: 1.0, green: 0.86, blue: 0.55, alpha: 1.0)
        light.intensity = 4000                 // was 1500 — invisible outdoors against daylight
        light.attenuationRadius = 3.0
        let lightEntity = Entity()
        lightEntity.position.y = 0.4           // lifted off the plane so it lights the zone, not one spot
        lightEntity.components.set(light)
        glow.addChild(lightEntity)

        // Slow, gentle breathing pulse — distinct cadence from the ring's
        // faster 0.8s pulse so the two don't read as one flat blink. Kept
        // subtle (0.97–1.03) since a 3.6 m plane breathing hard would look
        // like the ground itself warping.
        let up = try? AnimationResource.generate(with: FromToByAnimation<Transform>(
            from: Transform(scale: SIMD3<Float>(repeating: 0.97)),
            to:   Transform(scale: SIMD3<Float>(repeating: 1.03)),
            duration: 1.4,
            timing: .easeInOut,
            bindTarget: .transform
        ))
        let down = try? AnimationResource.generate(with: FromToByAnimation<Transform>(
            from: Transform(scale: SIMD3<Float>(repeating: 1.03)),
            to:   Transform(scale: SIMD3<Float>(repeating: 0.97)),
            duration: 1.4,
            timing: .easeInOut,
            bindTarget: .transform
        ))
        if let up, let down,
           let anim = try? AnimationResource.sequence(with: [up, down]).repeat() {
            glow.playAnimation(anim)
        }

        return glow
    }

    /// Hologram-style grid texture for the search-area plane: warm amber
    /// gridlines on transparent, radially faded (destinationIn with a
    /// radial gradient) so the 3.6 m plane reads as a soft-edged scan zone
    /// instead of a hard square tile. Built once and cached — every
    /// tool-finder session reuses the same texture.
    private static let searchGridTexture: TextureResource? = {
        let size = CGSize(width: 512, height: 512)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.clear(CGRect(origin: .zero, size: size))

            // A soft warm wash inside the grid so the zone reads as a lit
            // patch of ground rather than bare lines on nothing — the old
            // grid-only texture was mostly transparent, which is why the
            // whole area came across as dark.
            if let wash = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                     colors: [UIColor(red: 1.0, green: 0.88, blue: 0.58, alpha: 0.42).cgColor,
                                              UIColor(red: 1.0, green: 0.82, blue: 0.45, alpha: 0.10).cgColor] as CFArray,
                                     locations: [0, 1]) {
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                cg.drawRadialGradient(wash, startCenter: c, startRadius: 0,
                                      endCenter: c, endRadius: size.width / 2, options: [])
            }

            let cells = 12
            let step = size.width / CGFloat(cells)
            UIColor(red: 1.0, green: 0.92, blue: 0.70, alpha: 1.0).setStroke()
            cg.setLineWidth(3.5)
            for i in 0...cells {
                let x = CGFloat(i) * step
                cg.move(to: CGPoint(x: x, y: 0)); cg.addLine(to: CGPoint(x: x, y: size.height))
                cg.move(to: CGPoint(x: 0, y: x)); cg.addLine(to: CGPoint(x: size.width, y: x))
            }
            cg.strokePath()

            // Radial fade to transparent at the rim.
            cg.setBlendMode(.destinationIn)
            let colors = [UIColor.white.withAlphaComponent(1).cgColor,
                          UIColor.white.withAlphaComponent(0).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                         colors: colors, locations: [0, 1]) {
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                cg.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                                      endCenter: center, endRadius: size.width / 2, options: [])
            }
        }
        guard let cgImage = image.cgImage else { return nil }
        return try? TextureResource.generate(from: cgImage, options: .init(semantic: .color))
    }()

    /// Bursts the indicator outward and removes it — called when content is placed.
    private func animateIndicatorAway() {
        guard let anchor = indicatorAnchor else { return }
        indicatorAnchor = nil
        indicatorRevealed = false
        for child in anchor.children {
            let target = Transform(scale: child.scale * 1.8,
                                   rotation: child.orientation,
                                   translation: child.position)
            child.move(to: target, relativeTo: child.parent, duration: 0.25,
                       timingFunction: .easeOut)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            anchor.removeFromParent()
        }
    }
}

// MARK: - ARSessionDelegate

extension ARSceneController: ARSessionDelegate {
    nonisolated func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        guard anchors.contains(where: { $0 is ARPlaneAnchor }) else { return }
        Task { @MainActor in self.isTracking = true }
    }
}
