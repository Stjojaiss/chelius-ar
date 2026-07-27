import SwiftUI
import SceneKit

/// Renders a tool's USDZ model in an SCNView for use in the tool-collection splash screen
/// or as a small toolkit icon.
/// The model floats and rotates gently on a transparent background.
struct ToolSceneView: UIViewRepresentable {
    let toolKind: ToolKind
    /// Lower FPS (e.g. 15) for small HUD icons to save GPU. Default 60 for splash screens.
    var preferredFPS: Int = 60

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = UIColor.clear
        view.allowsCameraControl = false
        view.antialiasingMode = preferredFPS < 30 ? .none : .multisampling4X
        view.autoenablesDefaultLighting = false
        view.preferredFramesPerSecond = preferredFPS

        let scene = SCNScene()

        // ── Lighting ───────────────────────────────────────────────────────
        let amb = SCNLight(); amb.type = .ambient; amb.intensity = 350; amb.temperature = 5200
        let ambNode = SCNNode(); ambNode.light = amb
        scene.rootNode.addChildNode(ambNode)

        let key = SCNLight(); key.type = .directional; key.intensity = 1600; key.temperature = 6000
        let keyNode = SCNNode(); keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-Float.pi * 0.35, Float.pi * 0.25, 0)
        scene.rootNode.addChildNode(keyNode)

        let rim = SCNLight(); rim.type = .directional; rim.intensity = 500; rim.temperature = 8000
        let rimNode = SCNNode(); rimNode.light = rim
        rimNode.eulerAngles = SCNVector3(Float.pi * 0.2, -Float.pi * 0.5, 0)
        scene.rootNode.addChildNode(rimNode)

        // ── Tool node ──────────────────────────────────────────────────────
        let tool = buildDisplayNode()
        scene.rootNode.addChildNode(tool)

        // Slow Y-axis spin for display (override any idle AR rotation)
        tool.removeAllAnimations()
        let spin = SCNAction.repeatForever(
            SCNAction.rotateBy(x: 0, y: CGFloat(Float.pi * 2), z: 0, duration: 6)
        )
        tool.runAction(spin)

        // Gentle bob
        let bobUp   = SCNAction.moveBy(x: 0, y: 0.005, z: 0, duration: 1.2)
        let bobDown = bobUp.reversed()
        bobUp.timingMode = .easeInEaseOut; bobDown.timingMode = .easeInEaseOut
        tool.runAction(SCNAction.repeatForever(SCNAction.sequence([bobUp, bobDown])))

        // ── Camera ─────────────────────────────────────────────────────────
        // Positioned further back so models appear at a comfortable scale.
        let camera = SCNCamera()
        camera.fieldOfView = 38
        camera.automaticallyAdjustsZRange = true
        let camNode = SCNNode(); camNode.camera = camera
        camNode.position = SCNVector3(0, 0.04, 0.28)
        scene.rootNode.addChildNode(camNode)
        view.pointOfView = camNode

        view.scene = scene
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    // MARK: - Loader

    private func buildDisplayNode() -> SCNNode {
        switch toolKind {
        case .hammer:
            if let n = loadUSDZ(named: "Hammer") {
                n.scale = SCNVector3(0.10, 0.10, 0.10)
                // Upright display pose — slight lean-back so it reads clearly
                n.eulerAngles = SCNVector3(Float.pi / 2 + Float.pi / 14, 0, -Float.pi / 10)
                return n
            }
        case .lupe:
            let name = Bundle.main.url(forResource: "Lupe", withExtension: "usdz") != nil ? "Lupe" : "lupe"
            if let n = loadUSDZ(named: name) {
                n.scale = SCNVector3(0.09, 0.09, 0.09)
                return n
            }
        case .notizbuch:
            if let n = loadUSDZ(named: "Notebook chelius") {
                n.scale = SCNVector3(0.09, 0.09, 0.09)
                return n
            }
        }
        // Procedural fallback
        let n = ToolGeometryBuilder.build(kind: toolKind)
        n.removeAllAnimations()
        n.eulerAngles = SCNVector3(0, 0, 0)
        return n
    }

    private func loadUSDZ(named name: String) -> SCNNode? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let scene = try? SCNScene(url: url, options: [.checkConsistency: false])
        else { return nil }
        let container = SCNNode()
        while let child = scene.rootNode.childNodes.first {
            container.addChildNode(child)
        }
        return container
    }
}
