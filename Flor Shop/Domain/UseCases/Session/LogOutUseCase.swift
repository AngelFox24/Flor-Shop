import Foundation

nonisolated protocol LogOutUseCase: Sendable {
    @concurrent func execute() async
}

nonisolated final class LogOutInteractor: LogOutUseCase {
    private let sessionRepository: any SessionRepository

    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }

    @concurrent func execute() async {
        self.sessionRepository.clear()
    }
}
