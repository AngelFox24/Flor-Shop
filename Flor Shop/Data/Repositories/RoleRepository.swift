import Foundation
import FlorShopDTOs

protocol RoleRepository {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
    func getRole(roleCic: String) async throws -> Role
    func getAllPermission() async throws -> [Permissions]
    func save(dto: RoleServerDTO) async throws
}

public class RoleRepositoryImpl: RoleRepository {
    let localManager: LocalRoleManager
    let remoteManager: RemoteRoleManager
    let cloudBD = true
    init(
        localManager: LocalRoleManager,
        remoteManager: RemoteRoleManager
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
