import Foundation
import FlorShopDTOs

@MainActor
@Observable
final class CompanySelectionViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var companies: [CompanyResponseDTO] = []
    func loadInfo(provider: AuthProvider, token: String, sessionManager: SessionManager) async {
        do {
            self.companies = try await sessionManager.login(provider: provider, token: token)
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
