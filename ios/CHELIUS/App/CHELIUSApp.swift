import SwiftUI

@main
struct CHELIUSApp: App {
    @StateObject private var coordinator = AppCoordinator()

    init() {
        AppAppearance.apply()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(coordinator)
                .task {
                    // Resume from last saved progress after onboarding
                    // (called once the app finishes its initial setup)
                }
        }
    }
}
