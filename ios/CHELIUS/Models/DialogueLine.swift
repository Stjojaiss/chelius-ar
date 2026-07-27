import Foundation

/// A single auto-narration line from Chelius, shown at a specific experience phase.
struct DialogueLine: Identifiable, Codable {
    let id: String
    /// Phase key matching ExperiencePhase.rawValue.
    let phase: String
    let text: String
    /// How long (seconds) the bubble stays visible before auto-dismissing.
    let durationHint: TimeInterval
}

/// Experience phases where Chelius narrates.
enum ExperiencePhase: String, Codable, CaseIterable {
    case cheliusMeeting         // First AR encounter
    case notebookGift           // Notebook handed over
    case walkingToHammer        // GPS walk to hammer waypoint
    case hammerFound            // Hammer collected in AR
    case walkingToLupe          // GPS walk to lupe waypoint
    case lupeFound              // Lupe collected in AR
    case mapReveal              // Map shown after both tools collected
    case walkingToStone         // GPS walk to stone
    case stoneRevealed          // Stone found in AR
    case hammerMinigame         // During hammering
    case lupeMinigame           // During magnifying
    case outro                  // Final diary narration
}
