import Foundation

protocol RolesUseCase {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
}
final class RolesInteractor: RolesUseCase {
    private let roleRepository: RoleRepository
    
    init(roleRepository: RoleRepository) {
        self.roleRepository = roleRepository
    }
     
    func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        try await self.roleRepository.getAllActiveRolesWithoutPermissions()
    }
}
