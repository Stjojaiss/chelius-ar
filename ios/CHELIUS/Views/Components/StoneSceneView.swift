import SwiftUI
import SceneKit

/// A SceneKit view for displaying a 3-D Melaquarzdiorit stone model.
struct StoneSceneView: UIViewRepresentable {
    let artifactKind: Artifact.Kind

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = UIColor(BrandTokens.Color.sediment)
        scnView.autoenablesDefaultLighting = true
        scnView.allowsCameraControl = true

        let scene = SCNScene()

        // Melaquartz diorite uses the classic builder; the side-find stones
        // come from the procedural collectible builder.
        let stoneNode: SCNNode
        if artifactKind == .prizedStone {
            stoneNode = StoneGeometryBuilder.buildMelaquarzdiorit()
        } else {
            stoneNode = CollectibleStoneBuilder.build(kind: artifactKind)
        }
        scene.rootNode.addChildNode(stoneNode)

        // Gentle ambient rotation so the stone looks alive
        let spin = SCNAction.repeatForever(
            SCNAction.rotateBy(x: 0, y: CGFloat(Float.pi * 2), z: 0, duration: 8)
        )
        stoneNode.runAction(spin)

        scnView.scene = scene
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}
