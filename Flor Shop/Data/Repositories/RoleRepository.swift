import Foundation
import FlorShopDTOs

protocol RoleRepository {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
}

public class RoleRepositoryImpl: RoleRepository {
    let localManager: LocalRoleManager
//    let remoteManager: RemoteProductManager
    let cloudBD = true
    init(
        localManager: LocalRoleManager//,
//        remoteManager: RemoteProductManager
    ) {
        self.localManager = localManager
//        self.remoteManager = remoteManager
    }
    func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        try await self.localManager.getAllActiveRolesWithoutPermissions()
    }
}
