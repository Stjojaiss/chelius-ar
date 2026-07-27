import SwiftUI

/// Design-token namespace (ADR 0001).
/// All hard-coded values live here; nothing else in the codebase uses magic numbers.
enum BrandTokens {

    // MARK: – Color
    enum Color {
        /// Deep warm brown – primary background
        static let sediment      = SwiftUI.Color(red: 0.14, green: 0.11, blue: 0.09)
        /// Warm aged cream – primary text / parchment surfaces
        static let parchment     = SwiftUI.Color(red: 0.96, green: 0.92, blue: 0.82)
        /// Antique gold – UI chrome / borders / accents
        static let brass         = SwiftUI.Color(red: 0.88, green: 0.72, blue: 0.42)
        /// Hot orange-red – highlight / master beat / magma accents
        static let magma         = SwiftUI.Color(red: 0.93, green: 0.38, blue: 0.16)
        /// Cool mid-gray – secondary text / disabled states (brightened for legibility)
        static let graniteMist   = SwiftUI.Color(red: 0.75, green: 0.73, blue: 0.70)
        /// Slightly elevated surface over sediment
        static let quartzSurface = SwiftUI.Color(red: 0.20, green: 0.17, blue: 0.14)
    }

    // MARK: – Spacing (4-pt grid)
    enum Space {
        static let s1: CGFloat =  4
        static let s2: CGFloat =  8
        static let s3: CGFloat = 12
        static let s4: CGFloat = 16
        static let s5: CGFloat = 20
        static let s6: CGFloat = 24
        static let s7: CGFloat = 28
        static let s8: CGFloat = 32
        static let s9: CGFloat = 40
    }

    // MARK: – Motion
    enum Motion {
        static let standard = Animation.easeInOut(duration: 0.35)
        static let fast     = Animation.easeInOut(duration: 0.20)
        static let slow     = Animation.easeInOut(duration: 0.60)
    }

    // MARK: – Typeface
    enum Typeface {
        /// Secondary labels, chips — 17 pt serif medium
        static let caption  = Font.system(.body, design: .serif).weight(.medium)
        /// Primary body / dialogue text — 20 pt serif semibold for easy reading on AR overlay
        static let body     = Font.system(.title3, design: .serif).weight(.semibold)
        /// Section headers and panel titles — 22 pt
        static let heading  = Font.system(.title2, design: .serif).weight(.bold)
        /// Large screen titles — 28 pt
        static let title    = Font.system(.title, design: .serif).weight(.bold)
    }

    // MARK: – Corner Radius
    enum Radius {
        static let sm:   CGFloat =  6
        static let md:   CGFloat = 10
        static let card: CGFloat = 14
        static let lg:   CGFloat = 20
    }
}
