import Foundation
import FlorShopDTOs

nonisolated protocol GetSubsidiariesUseCase: Sendable {
    @concurrent func execute(companyCic: String) async throws -> [SubsidiaryResponseDTO]
}

nonisolated final class GetSubsidiariesInteractor: GetSubsidiariesUseCase {
    private let sessionRepository: any SessionRepository

    init(
        sessionRepository: any SessionRepository
    ) {
        self.sessionRepository = sessionRepository
    }

    @concurrent func execute(companyCic: String) async throws -> [SubsidiaryResponseDTO] {
        return try await self.sessionRepository.getSubsidiaries(companyCic: companyCic)
    }
}
