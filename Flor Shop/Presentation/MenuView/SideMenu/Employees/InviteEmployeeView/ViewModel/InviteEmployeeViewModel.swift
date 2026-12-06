import Foundation
import FlorShopDTOs

@Observable
final class InviteEmployeeViewModel {
    var email: String = ""
//    var roleCic: String?
    var role: Local?
    private let getEmployeesUseCase: GetEmployeesUseCase
    init(getEmployeesUseCase: GetEmployeesUseCase) {
        self.getEmployeesUseCase = getEmployeesUseCase
    }
    func inviteEmployee() async throws {
        guard let role else { return }
        try await self.getEmployeesUseCase.inviteEmployee(email: email, roleCic: role.name)
    }
}
