import Foundation

/// A single entry in Karl Chelius's field notebook.
/// Entries are unlocked automatically as the user progresses through the experience.
struct NotebookEntry: Identifiable, Codable, Equatable {
    let id: String
    let kind: EntryKind
    let title: String
    /// Asset name (in Assets.xcassets) or document image filename.
    let imageName: String?
    let body: String
    let dateUnlocked: Date

    enum EntryKind: String, Codable {
        /// Achievement the user earns (tool collected, minigame completed, etc.)
        case achievement
        /// Scan or reproduction of a real Chelius document / field sketch.
        case cheliusDocument
        /// Photo/screenshot the user captures inside the app.
        case userPhoto
    }
}
