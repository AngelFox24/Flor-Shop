import Foundation

struct InvitationViewModelFactory {
    static func getViewModel(sessionContainer: SessionContainer) -> InvitationViewModel {
        return InvitationViewModel(
            invitationUseCase: getInvitationUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getInvitationUseCase(sessionContainer: SessionContainer) -> any InvitationUseCase {
        return InvitationInteractor(subsidiaryRepository: sessionContainer.subsidiaryRepository)
    }
}
