import Foundation

/// Persists GameProgress as a JSON file in the app's Documents directory.
/// Survives app kill and phone power-off.
@MainActor
final class ProgressStore: ObservableObject {
    static let shared = ProgressStore()

    @Published private(set) var progress: GameProgress

    private let fileURL: URL

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = docs.appendingPathComponent("game-progress.json")
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = saved
        } else {
            self.progress = .empty
        }
        // Backfill: stones cracked before the artifact-collection system
        // existed should appear in the collection after updating the app.
        var migrated = false
        if (progress.hasCompletedHammerMinigame || progress.hasCompletedLupeMinigame),
           !progress.collectedArtifactIDs.contains("prized-stone") {
            progress.collectedArtifactIDs.insert("prized-stone")
            migrated = true
        }
        // The collection is stones only — the ink bottle briefly granted with
        // the notebook gift (6 Jul build) is removed from existing saves.
        if progress.collectedArtifactIDs.remove("ink-bottle") != nil {
            progress.notebookEntries.removeAll { $0.id == "achievement-artifact-ink-bottle" }
            migrated = true
        }
        if migrated { save() }
    }

    /// Applies a mutation and atomically writes to disk.
    func update(_ mutation: (inout GameProgress) -> Void) {
        mutation(&progress)
        progress.lastSavedDate = Date()
        save()
    }

    /// Adds a notebook entry once (no duplicates by id).
    func addNotebookEntry(id: String,
                          kind: NotebookEntry.EntryKind = .achievement,
                          title: String,
                          imageName: String? = nil,
                          body: String) {
        update { p in
            let entry = NotebookEntry(
                id: id,
                kind: kind,
                title: title,
                imageName: imageName,
                body: body,
                dateUnlocked: Date()
            )
            if !p.notebookEntries.contains(where: { $0.id == entry.id }) {
                p.notebookEntries.append(entry)
            }
        }
    }

    /// Collect a tool and unlock its notebook achievement.
    func collectTool(_ tool: Tool) {
        update { p in
            p.collectedToolIDs.insert(tool.id)
            let entry = NotebookEntry(
                id: "achievement-tool-\(tool.id)",
                kind: .achievement,
                title: "\(tool.name) found",
                imageName: nil,
                body: tool.shortDescription,
                dateUnlocked: Date()
            )
            if !p.notebookEntries.contains(where: { $0.id == entry.id }) {
                p.notebookEntries.append(entry)
            }
        }
    }

    /// Collect a belonging from the catalog: persists it, unlocks its
    /// notebook achievement, and plays its catch sound. Safe to call twice.
    func collectArtifact(_ id: String) {
        guard let artifact = BelongingsCatalog.artifact(id),
              !progress.collectedArtifactIDs.contains(id) else { return }
        update { p in
            p.collectedArtifactIDs.insert(id)
            let entry = NotebookEntry(
                id: "achievement-artifact-\(id)",
                kind: .achievement,
                title: "\(artifact.name) collected",
                imageName: nil,
                body: artifact.shortDescription,
                dateUnlocked: Date()
            )
            if !p.notebookEntries.contains(where: { $0.id == entry.id }) {
                p.notebookEntries.append(entry)
            }
        }
        SoundEngine.shared.play(artifact.catchAudioKey, volume: 0.9)
        HapticEngine.collect()
    }

    /// Mark a minigame as completed and unlock its achievement.
    func completeMinigame(_ key: String, title: String, body: String) {
        update { p in
            p.completedMinigames.insert(key)
            let entry = NotebookEntry(
                id: "achievement-\(key)",
                kind: .achievement,
                title: title,
                imageName: nil,
                body: body,
                dateUnlocked: Date()
            )
            if !p.notebookEntries.contains(where: { $0.id == entry.id }) {
                p.notebookEntries.append(entry)
            }
        }
    }

    /// Add a Chelius document entry (bundled historical document).
    func unlockCheliusDocument(id: String, title: String, imageName: String, body: String) {
        update { p in
            let entry = NotebookEntry(
                id: "doc-\(id)",
                kind: .cheliusDocument,
                title: title,
                imageName: imageName,
                body: body,
                dateUnlocked: Date()
            )
            if !p.notebookEntries.contains(where: { $0.id == entry.id }) {
                p.notebookEntries.append(entry)
            }
        }
    }

    /// Reset all progress (for testing / master unlock).
    func reset() {
        progress = .empty
        save()
    }

    // MARK: - Private

    private func save() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
