import Foundation

/// Complete snapshot of the player's progress through the CHELIUS experience.
/// Codable for JSON persistence to the Documents directory.
struct GameProgress: Codable, Equatable {
    var currentPhase: ExperiencePhase
    var collectedToolIDs: Set<String>
    var collectedArtifactIDs: Set<String>
    var visitedMarkerIDs: Set<String>
    var completedMinigames: Set<String>     // e.g. "hammer-melaquarzdiorit"
    var notebookEntries: [NotebookEntry]
    var lastSavedDate: Date

    static let empty = GameProgress(
        currentPhase: .cheliusMeeting,
        collectedToolIDs: [],
        collectedArtifactIDs: [],
        visitedMarkerIDs: [],
        completedMinigames: [],
        notebookEntries: [],
        lastSavedDate: .distantPast
    )

    var hasCollectedTool: Bool { !collectedToolIDs.isEmpty }
    var hasCompletedHammerMinigame: Bool { completedMinigames.contains("hammer-melaquarzdiorit") }
    var hasCompletedLupeMinigame: Bool { completedMinigames.contains("lupe-melaquarzdiorit") }
}
