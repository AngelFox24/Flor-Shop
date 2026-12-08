import Foundation
import FlorShopDTOs

protocol RolesUseCase {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
    func getRole(roleCic: String) async throws -> Role
    func getAllPermission() async throws -> [Permissions]
    func save(dto: RoleServerDTO) async throws
}
final class RolesInteractor: RolesUseCase {
    private let roleRepository: RoleRepository
    
    init(roleRepository: RoleRepository) {
        self.roleRepository = roleRepository
    }
     
    func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        try await self.roleRepository.getAllActiveRolesWithoutPermissions()
    }
     
    func getRole(roleCic: String) async throws -> Role {
        try await self.roleRepository.getRole(roleCic: roleCic)
    }
     
    func getAllPermission() async throws -> [Permissions] {
        try await self.roleRepository.getAllPermission()
    }
     
    func save(dto: RoleServerDTO) async throws {
        try await self.roleRepository.save(dto: dto)
    }
}
