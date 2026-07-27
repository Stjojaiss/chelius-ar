import Foundation

/// Editorial video/media links shown as banners in the Field Collection
/// ("The Story Behind the Stones").
///
/// ── HOW TO ADD A VIDEO ─────────────────────────────────────────────────
/// Add an entry below. Direct media URLs (.mp4 / .m3u8) play in-app in a
/// player sheet; every other URL (YouTube, Geopark website …) opens in the
/// browser. Entries with `url: nil` are hidden — use them as prepared slots.
struct MediaLink: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let systemImage: String
    let url: URL?

    /// True when the URL can be played by AVPlayer directly.
    var playsInApp: Bool {
        guard let url else { return false }
        return ["mp4", "m4v", "mov", "m3u8"].contains(url.pathExtension.lowercased())
    }
}

enum MediaLinksCatalog {
    static let all: [MediaLink] = [
        MediaLink(
            id: "felsenmeer-formation",
            title: "How the Felsenmeer Formed",
            subtitle: "340 million years — from magma to a sea of boulders",
            systemImage: "mountain.2.fill",
            url: URL(string: "https://youtu.be/cMqaHUIkA1E")
        ),
        MediaLink(
            id: "geopark-portrait",
            title: "UNESCO Geopark Bergstraße-Odenwald",
            subtitle: "A portrait of the region Chelius mapped",
            systemImage: "globe.europe.africa.fill",
            url: nil   // TODO: paste video link
        ),
    ]

    /// Only entries that actually have a destination.
    static var available: [MediaLink] {
        all.filter { $0.url != nil }
    }
}
