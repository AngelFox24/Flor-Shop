import Foundation
import FlorShopDTOs

@Observable
final class SubsidiarySelectionViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var subsidiaries: [SubsidiaryResponseDTO] = []
    func loadInfo(companyCic: String, sessionViewModel: SessionViewModel) async {
        do {
            self.subsidiaries = try await sessionViewModel.getSubsidiaries(companyCic: companyCic)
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
    func selectSubsidiary(subsidiaryCic: String, sessionViewModel: SessionViewModel) {
        Task { [self] in
            do {
                try await sessionViewModel.selectSubsidiary(subsidiaryCic: subsidiaryCic)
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
