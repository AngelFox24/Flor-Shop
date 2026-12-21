import Foundation
import SwiftUI
import FlorShopDTOs

@MainActor
@Observable
final class InvitationViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var invitations: [Invitation] = []
    private let invitationUseCase: InvitationUseCase
    
    init(
        invitationUseCase: InvitationUseCase
    ) {
        self.invitationUseCase = invitationUseCase
    }
    func loadInitialData() async {
        do {
            let subsidiaryInvitations = try await self.invitationUseCase.getSubsidiaryInvitations()
            self.invitations = subsidiaryInvitations.toListModel()
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.dismissAlert()
                self?.isLoading = false
            }))
            showAlert(alertInfo: alertInfo)
        }
    }
    func revokeInvitations(invitationCic: String) {
        Task {
            do {
                try await self.invitationUseCase.revokeInvitations(invitationCic: invitationCic)
                await loadInitialData()
            } catch {
                print("Error: \(error.localizedDescription)")
                let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self = self] in
                    self?.dismissAlert()
                    self?.isLoading = false
                }))
                showAlert(alertInfo: alertInfo)
            }
        }
    }
}
