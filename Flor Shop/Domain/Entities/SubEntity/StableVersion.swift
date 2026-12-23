import Foundation
import FlorShopDTOs

nonisolated struct StableVersion: Sendable {
    let minimumVersion: String
    let latestVersion: String
    let forceUpdate: Bool
    let maintenanceMode: Bool
    let lastChecked: Date
}

nonisolated extension AppConfigDTO {
    func toModel() -> StableVersion {
        return StableVersion(
            minimumVersion: self.minimumVersion,
            latestVersion: self.latestVersion,
            forceUpdate: self.forceUpdate,
            maintenanceMode: self.maintenanceMode,
            lastChecked: Date()
        )
    }
}
