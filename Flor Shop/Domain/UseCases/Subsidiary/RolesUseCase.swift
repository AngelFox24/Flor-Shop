import Foundation
import FlorShopDTOs

nonisolated protocol RolesUseCase: Sendable {
    @concurrent func getAllActiveRolesWithoutPermissions() async throws -> [Role]
    @concurrent func getRole(roleCic: String) async throws -> Role
    @concurrent func getAllPermission() async throws -> [Permissions]
    @concurrent func save(dto: RoleServerDTO) async throws
}
nonisolated final class RolesInteractor: RolesUseCase {
    private let roleRepository: any RoleRepository
    
    init(roleRepository: any RoleRepository) {
        self.roleRepository = roleRepository
    }
     
    @concurrent func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        try await self.roleRepository.getAllActiveRolesWithoutPermissions()
    }
     
    @concurrent func getRole(roleCic: String) async throws -> Role {
        try await self.roleRepository.getRole(roleCic: roleCic)
    }
     
    @concurrent func getAllPermission() async throws -> [Permissions] {
        try await self.roleRepository.getAllPermission()
    }
     
    @concurrent func save(dto: RoleServerDTO) async throws {
        try await self.roleRepository.save(dto: dto)
    }
}
