import CoreMotion
import Foundation

/// Monitors device motion and publishes hammer-swing events.
///
/// Usage:
/// 1. Call `start()` when a hammer minigame begins.
/// 2. Subscribe to `didDetectHammerSwing` (a closure) or observe `swingIntensity`.
/// 3. Call `stop()` when the minigame ends.
@MainActor
final class DeviceMotionService: ObservableObject {

    // MARK: - Published state

    /// Last measured swing intensity, 0…1, updated every motion sample.
    @Published private(set) var swingIntensity: Double = 0

    /// The total number of confirmed hammer-swing hits since `start()` was called.
    @Published private(set) var hitCount: Int = 0

    /// Called on the main actor each time a swing is confirmed.
    var didDetectHammerSwing: (() -> Void)?

    // MARK: - Private

    private let motion = CMMotionManager()
    private var lastHitTime: TimeInterval = 0

    /// Acceleration threshold (g) to count as a hammer swing.
    private let swingThreshold: Double = 2.5

    /// Minimum seconds between confirmed swings (debounce).
    private let debounceInterval: TimeInterval = 0.5

    // MARK: - Lifecycle

    func start() {
        guard motion.isDeviceMotionAvailable else { return }
        hitCount = 0
        lastHitTime = 0
        motion.deviceMotionUpdateInterval = 1.0 / 60.0
        motion.startDeviceMotionUpdates(to: .main) { [weak self] motionData, _ in
            guard let self, let data = motionData else { return }
            self.process(data)
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        swingIntensity = 0
    }

    // MARK: - Processing

    private func process(_ data: CMDeviceMotion) {
        let a = data.userAcceleration
        // Use Y (up/down) and Z (forward/backward) axes — typical hammering axes.
        let magnitude = sqrt(a.y * a.y + a.z * a.z)

        // Map to 0…1 intensity (capped at 2× threshold for display purposes)
        swingIntensity = min(1.0, magnitude / (swingThreshold * 2))

        // Threshold check + debounce
        guard magnitude > swingThreshold else { return }
        let now = data.timestamp
        guard now - lastHitTime > debounceInterval else { return }
        lastHitTime = now

        hitCount += 1
        didDetectHammerSwing?()
    }
}
