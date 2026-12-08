import Foundation

@MainActor
struct EditRoleViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> EditRoleViewModel {
        return EditRoleViewModel(
            rolesUseCase: getRoleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getRoleUseCase(sessionContainer: SessionContainer) -> RolesUseCase {
        return RolesInteractor(roleRepository: sessionContainer.roleRepository)
    }
}
