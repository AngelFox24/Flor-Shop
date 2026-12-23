import Foundation

struct InviteEmployeeViewModelFactory {
    static func getInviteEmployeeViewModel(sessionContainer: SessionContainer) -> InviteEmployeeViewModel {
        return InviteEmployeeViewModel(
            getEmployeesUseCase: getEmployeeUseCase(sessionContainer: sessionContainer),
            roleUseCase: getRoleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getEmployeeUseCase(sessionContainer: SessionContainer) -> any GetEmployeesUseCase {
        return GetEmployeesUseCaseInteractor(employeeRepository: sessionContainer.employeeRepository)
    }
    static private func getRoleUseCase(sessionContainer: SessionContainer) -> any RolesUseCase {
        return RolesInteractor(roleRepository: sessionContainer.roleRepository)
    }
}
