import Foundation

nonisolated protocol RegisterUseCase: Sendable {
    @concurrent func execute(registerStuff: RegisterStuffs) async throws -> SessionConfig
}

nonisolated final class RegisterInteractor: RegisterUseCase {
    private let sessionRepository: any SessionRepository
    
    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }
    @concurrent func execute(registerStuff: RegisterStuffs) async throws -> SessionConfig {
        return try await self.sessionRepository.register(registerStuff: registerStuff)
    }
}
