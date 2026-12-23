import Foundation

nonisolated protocol CreateSubsidiaryUseCase: Sendable {
    @concurrent func execute(subsidiary: Subsidiary) async throws
}
nonisolated final class CreateSubsidiaryInteractor: CreateSubsidiaryUseCase {
    private let subsidiaryRepository: any SubsidiaryRepository
    
    init(subsidiaryRepository: any SubsidiaryRepository) {
        self.subsidiaryRepository = subsidiaryRepository
    }
     
    @concurrent func execute(subsidiary: Subsidiary) async throws {
        return try await self.subsidiaryRepository.save(subsidiary: subsidiary)
    }
}
