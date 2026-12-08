import Foundation

@MainActor
struct RoleViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> RoleViewModel {
        return RoleViewModel(
            rolesUseCase: getRoleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getRoleUseCase(sessionContainer: SessionContainer) -> RolesUseCase {
        return RolesInteractor(roleRepository: sessionContainer.roleRepository)
    }
}
