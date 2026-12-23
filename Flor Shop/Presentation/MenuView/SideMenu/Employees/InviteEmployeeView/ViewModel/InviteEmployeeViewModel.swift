import Foundation
import SwiftUI
import FlorShopDTOs

@MainActor
@Observable
final class InviteEmployeeViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    var email: String = ""
    var availableRoles: [Role] = []
    var currentRole: Role?
    private let getEmployeesUseCase: GetEmployeesUseCase
    private let roleUseCase: RolesUseCase
    
    init(
        getEmployeesUseCase: GetEmployeesUseCase,
        roleUseCase: RolesUseCase
    ) {
        self.getEmployeesUseCase = getEmployeesUseCase
        self.roleUseCase = roleUseCase
    }
    
    func loadInitialData(dismiss: DismissAction) async {
        do {
            let roles = try await self.roleUseCase.getAllActiveRolesWithoutPermissions()
            self.availableRoles = roles
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.isLoading = false
                self?.dismissAlert()
                dismiss()
            }))
            showAlert(alertInfo: alertInfo)
        }
    }
    
    func inviteEmployee() async throws {
        guard let currentRole else {
            throw PresentationError.imcompleteFields("Se debe escoger almenos un rol")
        }
        try await self.getEmployeesUseCase.inviteEmployee(email: email, roleCic: currentRole.roleCic)
    }
    
    func dismissAlert() {
        self.alertInfo = nil
        self.alert = false
    }
}
