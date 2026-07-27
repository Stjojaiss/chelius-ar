import SceneKit
import UIKit

/// Builds and animates the Karl Chelius AR avatar.
/// Uses SCNReferenceNode (Apple-recommended USDZ loading) which keeps
/// the source scene alive and preserves skeletal animations correctly.
/// Falls back to procedural SceneKit geometry if no USDZ is found.
enum CheliusAvatarBuilder {

    // MARK: - USDZ Asset Names

    // Priority order: chatting animation preferred for initial placement.
    private static let animationCandidates = [
        "Meshy_AI_Animation_Stand_and_Chat",
        "Meshy_AI_Animation_Talk_with_Left_Hand_on_Hip",
        "Meshy_AI_Animation_Discuss_While_Moving",
        "Meshy_AI_Time_Traveling_Librar_0629103331_texture"
    ]

    // MARK: - Build

    /// Returns the root avatar node, scaled for AR.
    /// USDZ is returned if available in the bundle; procedural geometry otherwise.
    static func buildAvatar() -> SCNNode {
        if let node = loadUSDZAvatar() { return node }
        return buildProceduralAvatar()
    }

    // MARK: - Animations

    /// Start the idle sway animation (procedural nodes only).
    static func startIdleAnimation(on avatar: SCNNode) {
        guard avatar.name == "chelius-avatar-procedural" else { return }

        let swayRight = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(Float.pi / 60), duration: 1.2)
        let swayLeft  = SCNAction.rotateBy(x: 0, y: 0, z: -CGFloat(Float.pi / 60), duration: 1.2)
        let sway = SCNAction.repeatForever(SCNAction.sequence([
            swayRight.reversed(), swayLeft, swayLeft.reversed(), swayRight
        ]))
        avatar.runAction(sway, forKey: "idle")

        let bobUp   = SCNAction.moveBy(x: 0, y: 0.004, z: 0, duration: 1.0)
        avatar.runAction(SCNAction.repeatForever(SCNAction.sequence([bobUp, bobUp.reversed()])),
                         forKey: "idle-bob")
    }

    /// Turn the avatar toward a world-space point (procedural nodes only).
    static func animatePointAt(avatar: SCNNode, target: SCNVector3) {
        guard avatar.name == "chelius-avatar-procedural" else { return }

        let dx = target.x - avatar.position.x
        let dz = target.z - avatar.position.z
        let angle = atan2f(dx, dz)
        avatar.runAction(SCNAction.rotateTo(x: 0, y: CGFloat(angle), z: 0, duration: 0.5,
                                            usesShortestUnitArc: true))
        if let arm = avatar.childNode(withName: "left-arm", recursively: false) {
            arm.runAction(SCNAction.rotateTo(x: 0, y: 0, z: CGFloat(-Float.pi * 0.7),
                                             duration: 0.4, usesShortestUnitArc: true))
        }
    }

    // MARK: - USDZ Loaders

    private static func loadUSDZAvatar() -> SCNNode? {
        for name in animationCandidates {
            if let node = loadAnimation(named: name) {
                return node
            }
        }
        return nil
    }

    /// Load a specific animation clip by USDZ resource name.
    /// Uses SCNReferenceNode which preserves the full USD scene graph
    /// (including skeletal rigs and animations) and keeps the source
    /// scene alive for the node's lifetime.
    ///
    /// Orientation fix: Meshy AI exports with Z-up (USD/Blender convention),
    /// but SceneKit is Y-up.  Rotating –90° around X maps the model's Z-up
    /// into SceneKit's Y-up so the character stands upright on detected floors.
    /// - Parameter holdOnLastFrame: plays the clip once and freezes on its
    ///   final pose instead of looping — for clips whose END state is a calm
    ///   stance (e.g. Stand_Up3 settles into a relaxed idle) but whose full
    ///   motion would be too busy to loop forever.
    static func loadAnimation(named name: String, holdOnLastFrame: Bool = false) -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz") else {
            return nil
        }

        guard let refNode = SCNReferenceNode(url: url) else { return nil }
        refNode.load()

        // Confirm geometry was actually loaded
        guard !refNode.childNodes.isEmpty else { return nil }

        // ── Scale ────────────────────────────────────────────────────────
        // Meshy AI exports in metres; 1 unit ≈ 1 m → life-size (~1.7 m).
        refNode.scale = SCNVector3(1.0, 1.0, 1.0)

        // ── Shadows + Animations ─────────────────────────────────────────
        refNode.enumerateHierarchy { node, _ in
            node.castsShadow = true
            for key in node.animationKeys {
                guard let player = node.animationPlayer(forKey: key) else { continue }
                if holdOnLastFrame {
                    player.animation.repeatCount = 1
                    player.animation.isRemovedOnCompletion = false
                } else {
                    player.animation.repeatCount = .infinity
                }
                player.play()
            }
        }

        // ── Ground Placement ────────────────────────────────────────────
        // The Chelius USDZs (re-exported with Blender's convert_orientation
        // so the stage itself is upAxis="Y" with a baked, static corrective
        // root Xform) already load upright — no manual axis-correction
        // rotation needed. No foot-lift either: `refNode.boundingBox` on a
        // skinned reference node reports the BIND pose (same RealityKit
        // gotcha we already hit — see CheliusEntityBuilder.fixedScale doc),
        // not the actually playing clip, so it sent him floating. The
        // source mocap is already floor-referenced at y = 0; trust it.
        refNode.position.y = 0

        let container = SCNNode()
        container.name = "chelius-avatar-usdz"
        container.castsShadow = true   // ensure the wrapper also participates in shadow rendering
        container.addChildNode(refNode)

        return container
    }

    // MARK: - Procedural Fallback

    private static func buildProceduralAvatar() -> SCNNode {
        let root = SCNNode()
        root.name = "chelius-avatar-procedural"

        let torso = makeCylinder(radius: 0.06, height: 0.14, color: coatColor)
        torso.position = SCNVector3(0, 0.07, 0); torso.name = "torso"
        root.addChildNode(torso)

        let head = makeSphere(radius: 0.05, color: skinColor)
        head.position = SCNVector3(0, 0.20, 0); head.name = "head"
        root.addChildNode(head)

        let brim = makeCylinder(radius: 0.075, height: 0.010, color: hatColor)
        brim.position = SCNVector3(0, 0.253, 0)
        root.addChildNode(brim)
        let crown = makeCylinder(radius: 0.040, height: 0.045, color: hatColor)
        crown.position = SCNVector3(0, 0.278, 0)
        root.addChildNode(crown)

        let leftArm = makeCylinder(radius: 0.018, height: 0.10, color: coatColor)
        leftArm.eulerAngles = SCNVector3(0, 0, Float.pi / 4)
        leftArm.position = SCNVector3(-0.08, 0.10, 0); leftArm.name = "left-arm"
        root.addChildNode(leftArm)

        let rightArm = makeCylinder(radius: 0.018, height: 0.10, color: coatColor)
        rightArm.eulerAngles = SCNVector3(0, 0, -Float.pi / 4)
        rightArm.position = SCNVector3(0.08, 0.10, 0); rightArm.name = "right-arm"
        root.addChildNode(rightArm)

        let leftLeg = makeCylinder(radius: 0.020, height: 0.12, color: trouserColor)
        leftLeg.position = SCNVector3(-0.03, -0.06, 0)
        root.addChildNode(leftLeg)

        let rightLeg = makeCylinder(radius: 0.020, height: 0.12, color: trouserColor)
        rightLeg.position = SCNVector3(0.03, -0.06, 0)
        root.addChildNode(rightLeg)

        let notebook = makeBox(w: 0.03, h: 0.04, l: 0.008, color: leatherColor)
        notebook.position = SCNVector3(0.12, 0.07, 0.02)
        root.addChildNode(notebook)

        return root
    }

    // MARK: - Colours (procedural)

    private static let coatColor    = UIColor(red: 0.25, green: 0.20, blue: 0.15, alpha: 1)
    private static let skinColor    = UIColor(red: 0.87, green: 0.72, blue: 0.58, alpha: 1)
    private static let hatColor     = UIColor(red: 0.20, green: 0.15, blue: 0.10, alpha: 1)
    private static let trouserColor = UIColor(red: 0.18, green: 0.22, blue: 0.18, alpha: 1)
    private static let leatherColor = UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)

    // MARK: - Primitive Helpers

    private static func makeSphere(radius: CGFloat, color: UIColor) -> SCNNode {
        let geo = SCNSphere(radius: radius); geo.materials = [mat(color)]
        return SCNNode(geometry: geo)
    }
    private static func makeCylinder(radius: CGFloat, height: CGFloat, color: UIColor) -> SCNNode {
        let geo = SCNCylinder(radius: radius, height: height); geo.materials = [mat(color)]
        return SCNNode(geometry: geo)
    }
    private static func makeBox(w: CGFloat, h: CGFloat, l: CGFloat, color: UIColor) -> SCNNode {
        let geo = SCNBox(width: w, height: h, length: l, chamferRadius: 0.002); geo.materials = [mat(color)]
        return SCNNode(geometry: geo)
    }
    private static func mat(_ color: UIColor) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel     = .physicallyBased
        m.diffuse.contents  = color
        m.roughness.contents = 0.8
        m.metalness.contents = 0.0
        return m
    }
}
