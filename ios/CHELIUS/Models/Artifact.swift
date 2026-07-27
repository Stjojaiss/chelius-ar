import Foundation

/// A physical stone or object the walker can find and collect in the Geopark.
struct Artifact: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let kind: Kind
    let shortDescription: String
    let geologicalContext: String
    var isCollected: Bool

    enum Kind: String, Codable, CaseIterable {
        case buntsandstein  = "buntsandstein"
        case fernFossil     = "fern-fossil"
        case graniteQuartz  = "granite-quartz"
        case inkBottle      = "ink-bottle"
        case prizedStone    = "prized-stone"
    }

    /// The audio file stem used for the catch sound.
    var catchAudioKey: String { "catch-\(kind.rawValue)" }
}
