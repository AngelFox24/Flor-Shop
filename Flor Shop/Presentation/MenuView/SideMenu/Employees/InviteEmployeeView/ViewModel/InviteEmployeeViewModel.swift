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
    func inviteEmployee(back: @escaping () -> Void) async {
        do {
            try await inviteEmployee()
            back()
        } catch {
            guard !Task.isCancelled else { return }
            print("Error al registrar invitacion de empleado: \(error.localizedDescription)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Error al registrar invitacion de empleado: \(error.localizedDescription)",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
    
    func dismissAlert() {
        self.alertInfo = nil
        self.alert = false
    }
}
