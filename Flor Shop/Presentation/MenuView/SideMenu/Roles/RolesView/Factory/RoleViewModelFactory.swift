import Foundation

struct RoleViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> RoleViewModel {
        return RoleViewModel(
            rolesUseCase: getRoleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getRoleUseCase(sessionContainer: SessionContainer) -> any RolesUseCase {
        return RolesInteractor(roleRepository: sessionContainer.roleRepository)
    }
}
