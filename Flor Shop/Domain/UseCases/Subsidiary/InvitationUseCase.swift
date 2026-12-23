import Foundation
import FlorShopDTOs

nonisolated protocol InvitationUseCase: Sendable {
    @concurrent func getSubsidiaryInvitations() async throws -> [InvitationClientDTO]
    @concurrent func revokeInvitations(invitationCic: String) async throws
}
nonisolated final class InvitationInteractor: InvitationUseCase {
    private let subsidiaryRepository: any SubsidiaryRepository
    
    init(subsidiaryRepository: any SubsidiaryRepository) {
        self.subsidiaryRepository = subsidiaryRepository
    }
    
    @concurrent func getSubsidiaryInvitations() async throws -> [InvitationClientDTO] {
        return try await self.subsidiaryRepository.getSubsidiaryInvitations()
    }
    
    @concurrent func revokeInvitations(invitationCic: String) async throws {
        return try await self.subsidiaryRepository.revokeInvitations(invitationCic: invitationCic)
    }
}
