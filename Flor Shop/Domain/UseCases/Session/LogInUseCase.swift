import Foundation
import FlorShopDTOs

nonisolated protocol LogInUseCase: Sendable {
    @concurrent func execute(provider: AuthProvider, token: String) async throws
}

nonisolated final class LogInInteractor: LogInUseCase {
    private let sessionRepository: any SessionRepository
    
    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }
    @concurrent func execute(provider: AuthProvider, token: String) async throws {
        let _ = try await self.sessionRepository.logIn(provider: provider, token: token)
    }
}
