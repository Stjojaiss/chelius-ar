import SwiftUI
import UIKit

/// Configures global UIKit appearance proxies on launch.
enum AppAppearance {
    static func apply() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(BrandTokens.Color.sediment)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(BrandTokens.Color.parchment)
        ]
        UINavigationBar.appearance().standardAppearance  = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}
