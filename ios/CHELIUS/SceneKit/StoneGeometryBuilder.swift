import SceneKit
import UIKit

/// Builds and manages the Melaquarzdiorit stone node across all phases.
///
/// Model swap sequence:
///   1. buildMelaquarzdiorit()    → "stone with earth .usdz"  (placement + hammer phase)
///   2. swapToBroken(in:)        → "stone more broken.usdz"   (after final hammer hit)
///   3. swapToCrystalView(in:)   → "melaquarzdiorite.usdz"    (lupe phase)
///
/// All three methods share a container node ("stone-container") that keeps the
/// world position fixed while only the inner visual child ("stone-visual") is swapped.
enum StoneGeometryBuilder {

    // MARK: - Build

    /// Returns a container node with the initial stone-with-earth model as its visual child.
    static func buildMelaquarzdiorit() -> SCNNode {
        let container = SCNNode()
        container.name = "stone-container"

        let visual = loadInitialStone()
        visual.name = "stone-visual"
        container.addChildNode(visual)
        return container
    }

    /// Builds a standalone crystal-detail stone — used in the standalone lupe minigame
    /// (resume-from-progress path). Normal flow uses swapToCrystalView instead.
    static func buildCrystalStone() -> SCNNode {
        let container = SCNNode()
        container.name = "stone-container"
        let visual = loadCrystalVisual()
        visual.name = "stone-visual"
        container.addChildNode(visual)
        return container
    }

    // MARK: - Model Swaps

    /// Replaces the visual with the broken stone model.
    /// Called after the final hammer hit; fades smoothly between states.
    static func swapToBroken(in container: SCNNode) {
        guard container.name == "stone-container" else { return }
        let old = container.childNode(withName: "stone-visual", recursively: false)

        // Load broken model; try "stone more broken" then "broken stone rough"
        let broken = loadUSDZ(named: "stone more broken")
                  ?? loadUSDZ(named: "broken stone rough")
                  ?? buildProceduralBroken()
        broken.scale = SCNVector3(0.75, 0.75, 0.75)   // 5× — matches initial stone size
        broken.position.y = 0.12   // lift above AR floor
        broken.name  = "stone-visual"
        broken.opacity = 0
        container.addChildNode(broken)
        broken.runAction(SCNAction.fadeIn(duration: 0.35))

        old?.runAction(SCNAction.sequence([
            SCNAction.fadeOut(duration: 0.20),
            SCNAction.removeFromParentNode()
        ]))
    }

    /// Replaces the visual with the crystal-detail melaquarzdiorite model.
    /// Called when the user taps "Lupe benutzen" to enter the lupe phase.
    static func swapToCrystalView(in container: SCNNode) {
        guard container.name == "stone-container" else { return }
        let old = container.childNode(withName: "stone-visual", recursively: false)

        let crystal = loadCrystalVisual()
        crystal.name    = "stone-visual"
        crystal.opacity = 0
        container.addChildNode(crystal)
        crystal.runAction(SCNAction.fadeIn(duration: 0.50))

        old?.runAction(SCNAction.sequence([
            SCNAction.fadeOut(duration: 0.40),
            SCNAction.removeFromParentNode()
        ]))
    }

    // MARK: - Crystal Sparkle

    /// Drives emission glow on crystal inclusions (0…1).
    /// Works on procedural nodes only; USDZ models have baked materials.
    static func setCrystalSparkle(on container: SCNNode, intensity: Double) {
        guard container.name == "stone-container" else { return }
        let visual = container.childNode(withName: "stone-visual", recursively: false) ?? container
        let crystals = visual.childNodes.filter { $0.name?.hasPrefix("crystal-") == true }

        // If USDZ model — apply a subtle emission tint to all its materials
        if crystals.isEmpty {
            let clamped = CGFloat(max(0, min(1, intensity)))
            applyEmissionToAllMaterials(in: visual,
                color: UIColor(red:   0.55 * clamped,
                               green: 0.75 * clamped,
                               blue:  clamped,
                               alpha: clamped * 0.6))
            return
        }

        // Procedural crystals
        let brightness = Float(max(0, min(1, intensity)) * 0.9)
        for crystal in crystals {
            crystal.geometry?.firstMaterial?.emission.contents =
                UIColor(red:   CGFloat(brightness * 0.85),
                        green: CGFloat(brightness * 0.92),
                        blue:  CGFloat(brightness),
                        alpha: 1)
        }
    }

    // MARK: - Crack Animation

    /// Applies a progressive crack effect (progress 0…1) to the stone.
    /// Works on the container — scale pulse affects the entire visual child.
    static func applyCrack(to container: SCNNode, progress: Double) {
        let clamped = max(0, min(1, progress))

        // Scale pulse on container so it propagates to any visual child
        let punch = Float(1 + 0.04 * sin(.pi * Float(clamped)))
        container.scale = SCNVector3(punch, punch, punch)

        // Emission tint — traverse into the visual child for the material
        let visual = container.childNode(withName: "stone-visual", recursively: false) ?? container
        let t = CGFloat(clamped)
        firstGeometryMaterial(in: visual)?.emission.contents =
            UIColor(red: 0.93 * t, green: 0.20 * t, blue: 0.05 * t, alpha: t * 0.7)
    }

    // MARK: - Private Loaders

    private static func loadInitialStone() -> SCNNode {
        // Filename has a trailing space before the extension: "stone with earth .usdz"
        if let n = loadUSDZ(named: "stone with earth ") ?? loadUSDZ(named: "stone with earth") {
            n.scale = SCNVector3(0.75, 0.75, 0.75)   // 5× original — clearly visible in AR
            n.position.y = 0.12   // lift above AR floor
            return n
        }
        // Fallback: original model + procedural earth base
        if let n = loadUSDZ(named: "melaquarzdiorite") {
            n.scale = SCNVector3(0.60, 0.60, 0.60)   // 5× original
            n.position.y = 0.12
            addEarthBase(to: n)
            return n
        }
        return buildProceduralStone()
    }

    private static func loadCrystalVisual() -> SCNNode {
        if let n = loadUSDZ(named: "melaquarzdiorite") {
            n.scale = SCNVector3(0.60, 0.60, 0.60)   // 5× original
            return n
        }
        let proc = buildProceduralStone()
        attachCrystals(to: proc)
        return proc
    }

    // MARK: - Procedural Fallbacks

    private static func buildProceduralStone() -> SCNNode {
        let root = SCNNode()

        let sphere = SCNSphere(radius: 0.12)
        sphere.segmentCount = 48
        let mat = SCNMaterial()
        mat.lightingModel      = .physicallyBased
        mat.diffuse.contents   = UIColor(red: 0.15, green: 0.13, blue: 0.12, alpha: 1)
        mat.roughness.contents = 0.85
        mat.metalness.contents = 0.05
        sphere.materials = [mat]

        let node = SCNNode(geometry: sphere)
        node.scale = SCNVector3(1.0, 0.82, 0.95)
        root.addChildNode(node)
        addEarthBase(to: root)
        return root
    }

    private static func buildProceduralBroken() -> SCNNode {
        // Simple split-open fallback when no broken USDZ is available
        let root = SCNNode()
        for i in 0..<3 {
            let w = CGFloat(Float.random(in: 0.05...0.09))
            let h = CGFloat(Float.random(in: 0.04...0.07))
            let box = SCNBox(width: w, height: h, length: w, chamferRadius: w * 0.15)
            let mat = SCNMaterial()
            mat.lightingModel      = .physicallyBased
            mat.diffuse.contents   = UIColor(red: 0.20, green: 0.17, blue: 0.15, alpha: 1)
            mat.roughness.contents = 0.88
            box.materials = [mat]
            let n = SCNNode(geometry: box)
            let angle = Float(i) / 3.0 * Float.pi * 2
            n.position = SCNVector3(cos(angle) * 0.04, -0.02, sin(angle) * 0.04)
            root.addChildNode(n)
        }
        return root
    }

    // MARK: - Earth Base (procedural fallback decoration)

    private static func addEarthBase(to root: SCNNode) {
        let disc = SCNCylinder(radius: 0.09, height: 0.008)
        let earthMat = SCNMaterial()
        earthMat.lightingModel      = .physicallyBased
        earthMat.diffuse.contents   = UIColor(red: 0.24, green: 0.17, blue: 0.10, alpha: 1)
        earthMat.roughness.contents = 1.0
        earthMat.metalness.contents = 0.0
        disc.materials = [earthMat]
        let discNode = SCNNode(geometry: disc)
        discNode.name     = "earth-disc"
        discNode.position = SCNVector3(0, -0.055, 0)
        root.addChildNode(discNode)

        for i in 0..<7 {
            let r = Float.random(in: 0.004...0.011)
            let pebble = SCNSphere(radius: CGFloat(r))
            let pMat = SCNMaterial()
            pMat.lightingModel      = .physicallyBased
            pMat.diffuse.contents   = UIColor(red:   0.30 + CGFloat.random(in: 0...0.20),
                                               green: 0.24 + CGFloat.random(in: 0...0.12),
                                               blue:  0.18 + CGFloat.random(in: 0...0.08),
                                               alpha: 1)
            pMat.roughness.contents = 0.92
            pebble.materials = [pMat]
            let pNode = SCNNode(geometry: pebble)
            pNode.name = "earth-pebble-\(i)"
            let angle = Float(i) / 7.0 * Float.pi * 2 + Float.random(in: -0.3...0.3)
            let dist  = Float.random(in: 0.045...0.085)
            pNode.position = SCNVector3(cos(angle) * dist,
                                        -0.056 + Float.random(in: 0...0.006),
                                        sin(angle) * dist)
            root.addChildNode(pNode)
        }
    }

    // MARK: - Crystal Helpers

    private static func attachCrystals(to root: SCNNode) {
        let positions = distributedSpherePoints(count: 12, radius: 0.10)
        for (i, pos) in positions.enumerated() {
            let size = Float.random(in: 0.010...0.018)
            let crystal = SCNSphere(radius: CGFloat(size))
            let mat = SCNMaterial()
            mat.lightingModel      = .physicallyBased
            mat.diffuse.contents   = UIColor(red: 0.75, green: 0.85, blue: 0.90, alpha: 1)
            mat.metalness.contents = 0.9
            mat.roughness.contents = 0.08
            mat.emission.contents  = UIColor.black
            crystal.materials = [mat]
            let node = SCNNode(geometry: crystal)
            node.position = pos
            node.name = "crystal-\(i)"
            root.addChildNode(node)
        }
    }

    private static func distributedSpherePoints(count: Int, radius: Float) -> [SCNVector3] {
        var points: [SCNVector3] = []
        let goldenAngle: Float = .pi * (3 - sqrtf(5))
        for i in 0..<count {
            let y = 1 - (Float(i) / Float(count - 1)) * 2
            let r = sqrtf(max(0, 1 - y * y))
            let theta = goldenAngle * Float(i)
            points.append(SCNVector3(r * cosf(theta) * radius, y * radius, r * sinf(theta) * radius))
        }
        return points
    }

    // MARK: - USDZ Loader

    private static func loadUSDZ(named name: String) -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz") else { return nil }
        guard let scene = try? SCNScene(url: url, options: [.checkConsistency: false]) else { return nil }
        let container = SCNNode()
        while let child = scene.rootNode.childNodes.first {
            container.addChildNode(child)
        }
        return container
    }

    // MARK: - Material Helpers

    private static func firstGeometryMaterial(in node: SCNNode) -> SCNMaterial? {
        if let mat = node.geometry?.firstMaterial { return mat }
        for child in node.childNodes {
            if let mat = firstGeometryMaterial(in: child) { return mat }
        }
        return nil
    }

    private static func applyEmissionToAllMaterials(in node: SCNNode, color: UIColor) {
        node.geometry?.materials.forEach { $0.emission.contents = color }
        node.childNodes.forEach { applyEmissionToAllMaterials(in: $0, color: color) }
    }
}
