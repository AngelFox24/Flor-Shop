import Foundation

struct EditRoleViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> EditRoleViewModel {
        return EditRoleViewModel(
            rolesUseCase: getRoleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getRoleUseCase(sessionContainer: SessionContainer) -> any RolesUseCase {
        return RolesInteractor(roleRepository: sessionContainer.roleRepository)
    }
}
