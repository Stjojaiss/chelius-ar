import SwiftUI
import ARKit
import RealityKit

/// A reusable RealityKit ARView wrapper that drives `ARSceneController`.
/// Tap anywhere on the view to place the content on a detected horizontal surface.
struct ARExperienceView: UIViewRepresentable {

    let mode: ARSceneMode
    @ObservedObject var controller: ARSceneController

    // MARK: - UIViewRepresentable

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        // Tap-to-place gesture
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)

        controller.startSession(for: arView, mode: mode)
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // Mode changes should restart the session; handled by the parent view.
    }

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) {
        uiView.session.pause()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject {
        private let controller: ARSceneController

        init(controller: ARSceneController) {
            self.controller = controller
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = gesture.view as? ARView else { return }
            let point = gesture.location(in: arView)
            Task { @MainActor in
                // Priority: annotation pins → placed tool → placement raycast.
                if self.controller.tryAnnotationTap(at: point, in: arView) { return }
                if !self.controller.tryToolNodeTap(at: point, in: arView) {
                    self.controller.placeObject(at: point)
                }
            }
        }
    }
}
