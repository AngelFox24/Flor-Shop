import Foundation
import FlorShopDTOs

protocol InvitationUseCase {
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO]
    func revokeInvitations(invitationCic: String) async throws
}
final class InvitationInteractor: InvitationUseCase {
    private let subsidiaryRepository: SubsidiaryRepository
    
    init(subsidiaryRepository: SubsidiaryRepository) {
        self.subsidiaryRepository = subsidiaryRepository
    }
    
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO] {
        return try await self.subsidiaryRepository.getSubsidiaryInvitations()
    }
    
    func revokeInvitations(invitationCic: String) async throws {
        return try await self.subsidiaryRepository.revokeInvitations(invitationCic: invitationCic)
    }
}
