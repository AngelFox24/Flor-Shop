nonisolated protocol CheckLatestVersionUseCase: Sendable {
    @concurrent func execute() async throws -> StableVersion
}

nonisolated final class CheckLatestVersionInteractor: CheckLatestVersionUseCase {
    private let appConfigRepository: any AppConfigRepository
    
    init(
        appConfigRepository: any AppConfigRepository
    ) {
        self.appConfigRepository = appConfigRepository
    }
    @concurrent func execute() async throws -> StableVersion {
        return try await self.appConfigRepository.getAppConfig()
    }
}
