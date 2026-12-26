import Foundation
import SwiftUI
import FlorShopDTOs

@Observable
final class InviteEmployeeViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    var email: String = ""
    var availableRoles: [Role] = []
    var currentRole: Role?
    private let getEmployeesUseCase: any GetEmployeesUseCase
    private let roleUseCase: any RolesUseCase
    
    init(
        getEmployeesUseCase: any GetEmployeesUseCase,
        roleUseCase: any RolesUseCase
    ) {
        self.getEmployeesUseCase = getEmployeesUseCase
        self.roleUseCase = roleUseCase
    }
    
    func loadInitialData(dismiss: DismissAction) async {
        do {
            let roles = try await self.roleUseCase.getAllActiveRolesWithoutPermissions()
            self.availableRoles = roles
        } catch {
            self.isLoading = false
            await handle(error)
        }
    }
    
    func inviteEmployee() async throws {
        guard let currentRole else {
            throw AppError.clientBusiness(.invalidRequest, userMessage: "Se debe escoger almenos un rol", technicalMessage: "Se debe escoger almenos un rol")
        }
        try await self.getEmployeesUseCase.inviteEmployee(email: email, roleCic: currentRole.roleCic)
    }
    func inviteEmployee(back: @escaping () -> Void) async {
        do {
            try await inviteEmployee()
            back()
        } catch {
            guard !Task.isCancelled else { return }
            await handle(error)
        }
    }
    
    func dismissAlert() {
        self.alertInfo = nil
        self.alert = false
    }
}
