import Foundation
import FlorShopDTOs

nonisolated protocol RoleRepository: Sendable {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
    func getRole(roleCic: String) async throws -> Role
    func getAllPermission() async throws -> [Permissions]
    func save(dto: RoleServerDTO) async throws
}

nonisolated public final class RoleRepositoryImpl: RoleRepository {
    let localManager: any LocalRoleManager
    let remoteManager: any RemoteRoleManager
    init(
        localManager: any LocalRoleManager,
        remoteManager: any RemoteRoleManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        try await self.localManager.getAllActiveRolesWithoutPermissions()
    }
    
    func getRole(roleCic: String) async throws -> Role {
        try await self.localManager.getRole(roleCic: roleCic)
    }
    
    func getAllPermission() async throws -> [Permissions] {
        try await self.localManager.getAllPermission()
    }
    
    func save(dto: RoleServerDTO) async throws {
        try await self.remoteManager.save(dto: dto)
    }
}
