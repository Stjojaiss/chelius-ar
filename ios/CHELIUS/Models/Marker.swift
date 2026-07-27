import Foundation
import CoreLocation

/// A geographic point of interest in the Geopark.
/// Either an artifact marker (artifactID) or a tool waypoint (toolID).
struct Marker: Identifiable, Codable {
    let id: String
    let name: String
    let artifactID: String?     // Set for stone markers
    let toolID: String?         // Set for tool waypoints (hammer, lupe)
    let latitude: Double
    let longitude: Double
    var isVisited: Bool

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
