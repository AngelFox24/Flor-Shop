import Foundation

@MainActor
struct InvitationViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> InvitationViewModel {
        return InvitationViewModel(
            invitationUseCase: getInvitationUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getInvitationUseCase(sessionContainer: SessionContainer) -> InvitationUseCase {
        return InvitationInteractor(subsidiaryRepository: sessionContainer.subsidiaryRepository)
    }
}
