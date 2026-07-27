import Foundation

/// Typed access to UserDefaults for user-facing preferences.
final class Preferences: ObservableObject {
    static let shared = Preferences()

    private let defaults = UserDefaults.standard

    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding) }
    }
    @Published var audioEnabled: Bool {
        didSet { defaults.set(audioEnabled, forKey: Keys.audioEnabled) }
    }
    @Published var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }
    @Published var hasAcceptedGeoparkAgreement: Bool {
        didSet { defaults.set(hasAcceptedGeoparkAgreement, forKey: Keys.hasAcceptedGeoparkAgreement) }
    }

    private enum Keys {
        static let hasCompletedOnboarding       = "hasCompletedOnboarding"
        static let audioEnabled                 = "audioEnabled"
        static let hapticsEnabled               = "hapticsEnabled"
        static let hasAcceptedGeoparkAgreement  = "hasAcceptedGeoparkAgreement"
    }

    private init() {
        hasCompletedOnboarding      = defaults.bool(forKey: Keys.hasCompletedOnboarding)
        hasAcceptedGeoparkAgreement = defaults.bool(forKey: Keys.hasAcceptedGeoparkAgreement)
        audioEnabled    = defaults.object(forKey: Keys.audioEnabled)    as? Bool ?? true
        hapticsEnabled  = defaults.object(forKey: Keys.hapticsEnabled)  as? Bool ?? true
    }
}
