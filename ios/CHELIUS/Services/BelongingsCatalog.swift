import Foundation

/// The full catalog of collectible belongings, loaded from
/// `shared/belongings.json` (copied into the bundle by the
/// "Copy shared resources" build phase).
///
/// `GameProgress.collectedArtifactIDs` records which of these the walker
/// owns; the Notebook trophy wall and the Gallery both render from here.
enum BelongingsCatalog {
    static let all: [Artifact] = {
        guard let url = Bundle.main.url(forResource: "belongings",
                                        withExtension: "json",
                                        subdirectory: "shared"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Artifact].self, from: data)
        else { return [] }
        return list
    }()

    static func artifact(_ id: String) -> Artifact? {
        all.first { $0.id == id }
    }

    /// The collection shows stones/fossils only — the ink bottle stays a
    /// narrative prop, not a collectible.
    static var stones: [Artifact] {
        all.filter { $0.kind != .inkBottle }
    }
}
