import Foundation

nonisolated protocol LoadSessionUseCase: Sendable {
    @concurrent func execute() async -> SessionConfig?
}

nonisolated final class LoadSessionInteractor: LoadSessionUseCase {
    private let sessionRepository: any SessionRepository

    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }

    @concurrent func execute() async -> SessionConfig? {
        return self.sessionRepository.loadSession()
    }
}
