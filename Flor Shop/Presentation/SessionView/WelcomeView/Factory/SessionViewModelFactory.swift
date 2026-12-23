import Foundation

struct SessionViewModelFactory {
    static func getSessionViewModel() -> SessionViewModel {
        return getSessionViewModel(sessionRepository: AppContainer.shared.sessionRepository)
    }

    static func getSessionViewModel(sessionRepository: any SessionRepository) -> SessionViewModel {
        return SessionViewModel(
            logInUseCase: LogInInteractor(sessionRepository: sessionRepository),
            registerUseCase: RegisterInteractor(sessionRepository: sessionRepository),
            getSubsidiariesUseCase: GetSubsidiariesInteractor(sessionRepository: sessionRepository),
            selectSubsidiaryUseCase: SelectSubsidiaryInteractor(sessionRepository: sessionRepository),
            loadSessionUseCase: LoadSessionInteractor(sessionRepository: sessionRepository),
            logOutUseCase: LogOutInteractor(sessionRepository: sessionRepository)
        )
    }
}
