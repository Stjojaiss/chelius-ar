import Foundation

/// A collectible field tool the walker finds during the experience.
struct Tool: Identifiable, Codable, Equatable {
    let id: String
    let kind: ToolKind
    let name: String
    let shortDescription: String
    /// GPS Marker-ID where this tool is found. nil for Notizbuch (given by Chelius).
    let markerID: String?
    var isCollected: Bool
}

enum ToolKind: String, Codable, CaseIterable {
    case notizbuch  // Field notebook — given by Chelius at first meeting
    case hammer     // Geological hammer — found at GPS waypoint (first)
    case lupe       // Magnifying glass — found at GPS waypoint (second)

    var displayName: String {
        switch self {
        case .notizbuch: return "Field Notebook"
        case .hammer:    return "Hammer"
        case .lupe:      return "Magnifying Glass"
        }
    }

    var shortDescription: String {
        switch self {
        case .notizbuch: return "Karl Chelius's field notebook, 1888."
        case .hammer:    return "Geologist's hammer for cracking open rock."
        case .lupe:      return "Hand loupe for examining minerals."
        }
    }
}
