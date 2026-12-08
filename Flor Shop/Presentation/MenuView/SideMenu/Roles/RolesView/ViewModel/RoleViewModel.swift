import Foundation
import SwiftUI
import _PhotosUI_SwiftUI
import FlorShopDTOs
import Kingfisher

@MainActor
@Observable
final class RoleViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var availableRoles: [Role] = []
    private let rolesUseCase: RolesUseCase
    init(
        rolesUseCase: RolesUseCase
    ) {
        self.rolesUseCase = rolesUseCase
    }
    func loadInitialData() async {
        do {
            let roles = try await self.rolesUseCase.getAllActiveRolesWithoutPermissions()
            self.availableRoles = roles
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.dismissAlert()
                self?.isLoading = false
            }))
            showAlert(alertInfo: alertInfo)
        }
    }
}
