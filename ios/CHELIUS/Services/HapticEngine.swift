import CoreHaptics
import UIKit

/// Haptic feedback: simple UIKit generators for taps/selection, plus
/// CoreHaptics patterns for the experience's signature moments (hammer
/// strike, crystal shimmer, Chelius appearing). Devices without a haptics
/// engine fall back to the plain generators.
enum HapticEngine {

    // MARK: - Simple (UIKit)

    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }

    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    // MARK: - Signature Patterns (CoreHaptics)

    /// Deep, dull thud with a short rumble tail — rock absorbing a hammer blow.
    static func hammerStrike() {
        playPattern(events: [
            transient(time: 0, intensity: 1.0, sharpness: 0.25),
            continuous(time: 0.02, duration: 0.18, intensity: 0.55, sharpness: 0.1),
        ], fallback: { impact(.heavy) })
    }

    /// The final blow that cracks the stone: harder hit + longer rumble.
    static func stoneCrack() {
        playPattern(events: [
            transient(time: 0, intensity: 1.0, sharpness: 0.5),
            transient(time: 0.09, intensity: 0.8, sharpness: 0.3),
            continuous(time: 0.12, duration: 0.4, intensity: 0.6, sharpness: 0.15),
        ], fallback: { notification(.success) })
    }

    /// Fine, rising sparkle — crystals catching the light under the loupe.
    static func crystalShimmer() {
        var events: [CHHapticEvent] = []
        for i in 0..<7 {
            let t = Double(i) * 0.07
            events.append(transient(time: t,
                                    intensity: 0.25 + Float(i) * 0.08,
                                    sharpness: 0.8))
        }
        playPattern(events: events, fallback: { impact(.light) })
    }

    /// Soft swelling pulse — Chelius materializing in front of the walker.
    static func cheliusAppear() {
        playPattern(events: [
            continuous(time: 0, duration: 0.55, intensity: 0.45, sharpness: 0.2),
            transient(time: 0.55, intensity: 0.7, sharpness: 0.45),
        ], fallback: { impact(.soft) })
    }

    /// Crisp double-tick — a find joining the collection.
    static func collect() {
        playPattern(events: [
            transient(time: 0, intensity: 0.7, sharpness: 0.7),
            transient(time: 0.10, intensity: 1.0, sharpness: 0.9),
        ], fallback: { notification(.success) })
    }

    // MARK: - CoreHaptics plumbing

    private static var engine: CHHapticEngine? = {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return nil }
        guard let engine = try? CHHapticEngine() else { return nil }
        engine.isAutoShutdownEnabled = true
        engine.resetHandler = { try? engine.start() }
        return engine
    }()

    private static func playPattern(events: [CHHapticEvent], fallback: () -> Void) {
        guard let engine,
              let pattern = try? CHHapticPattern(events: events, parameters: []),
              (try? engine.start()) != nil,
              let player = try? engine.makePlayer(with: pattern),
              (try? player.start(atTime: CHHapticTimeImmediate)) != nil
        else {
            fallback()
            return
        }
    }

    private static func transient(time: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
        ], relativeTime: time)
    }

    private static func continuous(time: TimeInterval, duration: TimeInterval,
                                   intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticContinuous, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
        ], relativeTime: time, duration: duration)
    }
}
