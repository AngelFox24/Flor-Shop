import Foundation
import FlorShopDTOs

nonisolated protocol AppConfigRepository: Sendable {
    func getAppConfig() async throws -> StableVersion
}

nonisolated final class AppConfigRepositoryImpl: AppConfigRepository {
    let remoteManager: any RemoteAppConfigManager
    init(
        remoteManager: any RemoteAppConfigManager
    ) {
        self.remoteManager = remoteManager
    }
    func getAppConfig() async throws -> StableVersion {
        try await self.remoteManager.getAppConfig()
    }
}
