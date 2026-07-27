import SceneKit
import UIKit

/// Builds programmatic 3D tool nodes for the three collectible tools.
/// All geometry is created from SceneKit primitives — no asset files needed.
enum ToolGeometryBuilder {

    /// Build a SCNNode for the given tool kind.
    static func build(kind: ToolKind) -> SCNNode {
        switch kind {
        case .notizbuch: return buildNotizbuch()
        case .hammer:    return buildHammer()
        case .lupe:      return buildLupe()
        }
    }

    // MARK: - Notizbuch (Field Notebook)

    private static func buildNotizbuch() -> SCNNode {
        let root = SCNNode()

        // Cover — leather brown box
        let cover = SCNBox(width: 0.08, height: 0.11, length: 0.015, chamferRadius: 0.004)
        cover.materials = [leatherMaterial()]
        let coverNode = SCNNode(geometry: cover)
        root.addChildNode(coverNode)

        // Pages — slightly smaller, ivory/parchment
        let pages = SCNBox(width: 0.074, height: 0.104, length: 0.011, chamferRadius: 0.002)
        pages.materials = [parchmentMaterial()]
        let pagesNode = SCNNode(geometry: pages)
        pagesNode.position = SCNVector3(0.003, 0, 0.001)
        root.addChildNode(pagesNode)

        // Spine — thin dark strip on the left edge
        let spine = SCNBox(width: 0.008, height: 0.11, length: 0.016, chamferRadius: 0.002)
        spine.materials = [leatherMaterial(darker: true)]
        let spineNode = SCNNode(geometry: spine)
        spineNode.position = SCNVector3(-0.044, 0, 0)
        root.addChildNode(spineNode)

        // Brass corner pieces (4 corners)
        for (x, y) in [(-1, 1), (1, 1), (-1, -1), (1, -1)] as [(Int, Int)] {
            let corner = SCNBox(width: 0.008, height: 0.008, length: 0.017, chamferRadius: 0.001)
            corner.materials = [brassMaterial()]
            let cn = SCNNode(geometry: corner)
            cn.position = SCNVector3(Float(x) * 0.036, Float(y) * 0.05, 0)
            root.addChildNode(cn)
        }

        addIdleRotation(to: root, axis: SCNVector3(0, 1, 0), duration: 6)
        addGlowRing(to: root)
        return root
    }

    // MARK: - Lupe (Magnifying Glass)

    private static func buildLupe() -> SCNNode {
        // Try both casings since file may be named lupe.usdz or Lupe.usdz
        let lupeName = Bundle.main.url(forResource: "Lupe", withExtension: "usdz") != nil ? "Lupe" : "lupe"
        if let node = loadUSDZ(named: lupeName) {
            // Scale: 0.15 — 2× larger so it's easy to spot in AR
            node.scale = SCNVector3(0.15, 0.15, 0.15)
            let spinner = SCNNode()
            spinner.addChildNode(node)
            addIdleRotation(to: spinner, axis: SCNVector3(0, 1, 0), duration: 5)
            addGlowRing(to: spinner)
            return spinner
        }
        return buildLupeProcedural()
    }

    private static func buildLupeProcedural() -> SCNNode {
        let root = SCNNode()

        // Ring frame — torus, brass
        let ring = SCNTorus(ringRadius: 0.055, pipeRadius: 0.007)
        ring.materials = [brassMaterial()]
        let ringNode = SCNNode(geometry: ring)
        root.addChildNode(ringNode)

        // Lens — transparent disc
        let lens = SCNCylinder(radius: 0.052, height: 0.003)
        let lensMat = SCNMaterial()
        lensMat.lightingModel       = .physicallyBased
        lensMat.diffuse.contents    = UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 0.30)
        lensMat.metalness.contents  = 0.0
        lensMat.roughness.contents  = 0.0
        lensMat.isDoubleSided       = true
        lensMat.transparency        = 0.65
        lens.materials = [lensMat]
        let lensNode = SCNNode(geometry: lens)
        lensNode.rotation = SCNVector4(1, 0, 0, Float.pi / 2)
        root.addChildNode(lensNode)

        // Handle — cylinder, wood-brown
        let handle = SCNCylinder(radius: 0.008, height: 0.10)
        handle.materials = [woodMaterial()]
        let handleNode = SCNNode(geometry: handle)
        handleNode.position = SCNVector3(0.075, -0.055, 0)
        handleNode.eulerAngles = SCNVector3(0, 0, Float.pi / 4)
        root.addChildNode(handleNode)

        addIdleRotation(to: root, axis: SCNVector3(0, 1, 0), duration: 5)
        addGlowRing(to: root)
        return root
    }

    // MARK: - Hammer

    private static func buildHammer() -> SCNNode {
        // Try USDZ model first
        if let node = loadUSDZ(named: "Hammer") {
            // Scale: 0.18 — clearly visible in AR without being overwhelming
            node.scale = SCNVector3(0.18, 0.18, 0.18)
            // X rotation lays the hammer flat on the floor (parallel to ground plane).
            // Z rotation keeps the handle pointing sideways.
            // Inner node handles static orientation; outer spinner handles idle Y rotation
            // so the CABasicAnimation doesn't override eulerAngles.
            node.eulerAngles = SCNVector3(Float.pi / 2, 0, Float.pi / 2)

            let spinner = SCNNode()
            spinner.addChildNode(node)
            addIdleRotation(to: spinner, axis: SCNVector3(0, 1, 0), duration: 5)
            addGlowRing(to: spinner)
            return spinner
        }
        return buildHammerProcedural()
    }

    private static func buildHammerProcedural() -> SCNNode {
        let root = SCNNode()

        let head = SCNBox(width: 0.05, height: 0.04, length: 0.03, chamferRadius: 0.003)
        head.materials = [steelMaterial()]
        let headNode = SCNNode(geometry: head)
        headNode.position = SCNVector3(0, 0.05, 0)
        root.addChildNode(headNode)

        let face = SCNBox(width: 0.04, height: 0.002, length: 0.03, chamferRadius: 0.001)
        let faceMat = SCNMaterial()
        faceMat.lightingModel     = .physicallyBased
        faceMat.diffuse.contents  = UIColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1)
        faceMat.metalness.contents = 0.95
        faceMat.roughness.contents = 0.2
        face.materials = [faceMat]
        let faceNode = SCNNode(geometry: face)
        faceNode.position = SCNVector3(0, 0.071, 0)
        root.addChildNode(faceNode)

        let pick = SCNPyramid(width: 0.02, height: 0.025, length: 0.025)
        pick.materials = [steelMaterial()]
        let pickNode = SCNNode(geometry: pick)
        pickNode.position = SCNVector3(0, 0.05, 0)
        pickNode.eulerAngles = SCNVector3(0, 0, Float.pi)
        root.addChildNode(pickNode)

        let handle = SCNCylinder(radius: 0.007, height: 0.14)
        handle.materials = [woodMaterial()]
        let handleNode = SCNNode(geometry: handle)
        handleNode.position = SCNVector3(0, -0.03, 0)
        root.addChildNode(handleNode)

        addIdleRotation(to: root, axis: SCNVector3(0, 1, 0), duration: 5)
        addGlowRing(to: root)
        return root
    }

    // MARK: - Materials

    private static func brassMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel     = .physicallyBased
        m.diffuse.contents  = UIColor(red: 0.78, green: 0.62, blue: 0.32, alpha: 1)
        m.metalness.contents = 0.8
        m.roughness.contents = 0.3
        return m
    }

    private static func leatherMaterial(darker: Bool = false) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel     = .physicallyBased
        m.diffuse.contents  = darker
            ? UIColor(red: 0.22, green: 0.14, blue: 0.08, alpha: 1)
            : UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)
        m.roughness.contents = 0.9
        m.metalness.contents = 0.0
        return m
    }

    private static func parchmentMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel     = .physicallyBased
        m.diffuse.contents  = UIColor(red: 0.92, green: 0.87, blue: 0.76, alpha: 1)
        m.roughness.contents = 0.95
        m.metalness.contents = 0.0
        return m
    }

    private static func woodMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel     = .physicallyBased
        m.diffuse.contents  = UIColor(red: 0.45, green: 0.27, blue: 0.12, alpha: 1)
        m.roughness.contents = 0.85
        m.metalness.contents = 0.0
        return m
    }

    private static func steelMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel      = .physicallyBased
        m.diffuse.contents   = UIColor(red: 0.55, green: 0.55, blue: 0.58, alpha: 1)
        m.metalness.contents = 0.9
        m.roughness.contents = 0.35
        return m
    }

    // MARK: - Glow Ring

    /// Adds a pulsing emissive ring + warm point light beneath a tool node so it
    /// stands out in the AR environment and is easy to spot from a distance.
    static func addGlowRing(to node: SCNNode) {
        // Flat torus ring on the floor plane
        let ring = SCNTorus(ringRadius: 0.10, pipeRadius: 0.006)
        let ringMat = SCNMaterial()
        ringMat.lightingModel      = .constant          // unlit — always emissive
        ringMat.diffuse.contents   = UIColor(red: 0.95, green: 0.70, blue: 0.20, alpha: 1.0)
        ringMat.emission.contents  = UIColor(red: 0.95, green: 0.70, blue: 0.20, alpha: 1.0)
        ringMat.isDoubleSided      = true
        ring.materials = [ringMat]

        let ringNode = SCNNode(geometry: ring)
        ringNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)   // lay flat
        ringNode.position    = SCNVector3(0, -0.005, 0)          // just at floor level

        // Pulse opacity: 0.3 → 1.0 → 0.3, 1.4 s period
        let fadeTo  = SCNAction.fadeOpacity(to: 1.0, duration: 0.7)
        let fadeOut = SCNAction.fadeOpacity(to: 0.3, duration: 0.7)
        fadeTo.timingMode  = .easeInEaseOut
        fadeOut.timingMode = .easeInEaseOut
        ringNode.opacity = 0.3
        ringNode.runAction(.repeatForever(.sequence([fadeTo, fadeOut])),
                           forKey: "glow-pulse")

        node.addChildNode(ringNode)

        // Subtle warm point light — just enough to illuminate the floor ring,
        // kept intentionally low so it doesn't wash out USDZ texture maps.
        let light = SCNLight()
        light.type            = .omni
        light.color           = UIColor(red: 1.0, green: 0.80, blue: 0.40, alpha: 1.0)
        light.intensity       = 80
        light.attenuationStartDistance  = 0.05
        light.attenuationEndDistance    = 0.40
        let lightNode = SCNNode()
        lightNode.light    = light
        lightNode.position = SCNVector3(0, 0.04, 0)

        // Pulse intensity 60 → 140 in sync with ring
        let intensityUp   = SCNAction.customAction(duration: 0.7) { n, t in
            n.light?.intensity = 60 + 80 * CGFloat(t / 0.7)
        }
        let intensityDown = SCNAction.customAction(duration: 0.7) { n, t in
            n.light?.intensity = 140 - 80 * CGFloat(t / 0.7)
        }
        lightNode.runAction(.repeatForever(.sequence([intensityUp, intensityDown])),
                            forKey: "light-pulse")

        node.addChildNode(lightNode)
    }

    // MARK: - USDZ Loader

    /// Generic USDZ loader — returns nil if file isn't in the bundle yet.
    private static func loadUSDZ(named name: String) -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz") else { return nil }
        guard let scene = try? SCNScene(url: url, options: [.checkConsistency: false]) else { return nil }
        let container = SCNNode()
        while let child = scene.rootNode.childNodes.first {
            container.addChildNode(child)
        }
        return container
    }

    // MARK: - Idle Animation

    private static func addIdleRotation(to node: SCNNode, axis: SCNVector3, duration: TimeInterval) {
        let spin = CABasicAnimation(keyPath: "rotation")
        spin.fromValue = NSValue(scnVector4: SCNVector4(axis.x, axis.y, axis.z, 0))
        spin.toValue   = NSValue(scnVector4: SCNVector4(axis.x, axis.y, axis.z, Float.pi * 2))
        spin.duration  = duration
        spin.repeatCount = .infinity
        node.addAnimation(spin, forKey: "idle-spin")
    }
}
