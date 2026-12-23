import Foundation
import FlorShopDTOs

@MainActor
@Observable
final class SubsidiarySelectionViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var subsidiaries: [SubsidiaryResponseDTO] = []
    func loadInfo(companyCic: String, sessionManager: SessionManager) async {
        do {
            self.subsidiaries = try await sessionManager.getSubsidiaries(companyCic: companyCic)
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
    func selectSubsidiary(subsidiaryCic: String, sessionManager: SessionManager) {
        Task {
            do {
                try await sessionManager.selectSubsidiary(subsidiaryCic: subsidiaryCic)
            } catch {
                print("Error: \(error.localizedDescription)")
                self.showAlert(alertInfo: AlertInfo(
                    tittle: "Error",
                    message: error.localizedDescription,
                    mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                        self?.dismissAlert()
                    })
                ))
            }
        }
    }
}
