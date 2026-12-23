import Foundation

nonisolated protocol SelectSubsidiaryUseCase: Sendable {
    @concurrent func execute(subsidiaryCic: String) async throws -> SessionConfig
}

nonisolated final class SelectSubsidiaryInteractor: SelectSubsidiaryUseCase {
    private let sessionRepository: any SessionRepository

    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }

    @concurrent func execute(subsidiaryCic: String) async throws -> SessionConfig {
        return try await self.sessionRepository.selectSubsidiary(subsidiaryCic: subsidiaryCic)
    }
}
