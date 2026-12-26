import Foundation
import SwiftUI
import FlorShopDTOs

@Observable
final class InvitationViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var invitations: [Invitation] = []
    private let invitationUseCase: any InvitationUseCase
    
    init(
        invitationUseCase: any InvitationUseCase
    ) {
        self.invitationUseCase = invitationUseCase
    }
    func loadInitialData() async {
        do {
            let subsidiaryInvitations = try await self.invitationUseCase.getSubsidiaryInvitations()
            self.invitations = subsidiaryInvitations.toListModel()
        } catch {
            isLoading = false
            await handle(error)
        }
    }
    func revokeInvitations(invitationCic: String) {
        Task {
            do {
                try await self.invitationUseCase.revokeInvitations(invitationCic: invitationCic)
                await loadInitialData()
            } catch {
                isLoading = false
                await handle(error)
            }
        }
    }
}
