import Foundation
import SwiftUI
import FlorShopDTOs

enum SaveTransaction: Equatable {
    case none
    case save
}

@MainActor
@Observable
final class EditRoleViewModel: AlertPresenting, SaveTransactionHandling {
    //AlertPresenting
    var alert: Bool = false
    var alertInfo: AlertInfo?
    //Transaccionable
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    
    var roleCic: String? = nil
    var roleName: String = ""
    var roleNameIsDisable: Bool = false
    var isActive: Bool = true
    
    var allPermissions: [Permissions] = []
    var selectedPermissionKeys: Set<PermissionKey> = []
    var selectedPermissions: [PermissionKey] { Array(selectedPermissionKeys) }
    
    private let rolesUseCase: RolesUseCase
    init(
        rolesUseCase: RolesUseCase
    ) {
        self.rolesUseCase = rolesUseCase
    }
    
    func loadInitialData(roleCic: String?) async {
        do {
            let permissions = try await rolesUseCase.getAllPermission()
            var seen = Set<PermissionKey>()
            allPermissions = permissions.filter { seen.insert($0.key).inserted }

            if let roleCic {
                let role = try await rolesUseCase.getRole(roleCic: roleCic)
                selectedPermissionKeys = Set(role.permissions.map(\.key))
                self.roleName = role.name
                self.roleCic = role.roleCic
                self.isActive = role.isActive
                self.roleNameIsDisable = role.isSystemRole
            }
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.dismissAlert()
                self?.isLoading = false
            }))
            showAlert(alertInfo: alertInfo)
        }
    }
    // Helpers opcionales para la vista
    func isSelected(_ permission: Permissions) -> Bool {
        selectedPermissionKeys.contains(permission.key)
    }

    func toggle(_ permission: Permissions) {
        if selectedPermissionKeys.contains(permission.key) {
            selectedPermissionKeys.remove(permission.key)
        } else {
            selectedPermissionKeys.insert(permission.key)
        }
    }

    func saveRole(dismiss: DismissAction) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        let dto = RoleServerDTO(
            roleCic: roleCic,// nil al crear
            roleName: roleName,
            permissions: Array(selectedPermissionKeys),
            isActive: isActive
        )

        do {
            try await rolesUseCase.save(dto: dto)
            dismiss()
        } catch {
            print("Error: \(error.localizedDescription)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: error.localizedDescription,
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
}


