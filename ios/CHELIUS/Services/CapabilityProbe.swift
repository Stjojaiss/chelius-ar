import ARKit
import CoreLocation

/// Checks device capabilities required by the experience.
enum CapabilityProbe {
    static var supportsARWorldTracking: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    static var locationServicesEnabled: Bool {
        CLLocationManager.locationServicesEnabled()
    }
}
