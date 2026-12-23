import Foundation
import FlorShopDTOs

nonisolated protocol SubsidiaryRepository: Sendable {
    func save(subsidiary: Subsidiary) async throws
    func initialDataExist() async throws -> Bool
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO]
    func revokeInvitations(invitationCic: String) async throws
}

nonisolated final class SubsidiaryRepositoryImpl: SubsidiaryRepository {
    let localManager: any LocalSubsidiaryManager
    let remoteManager: any RemoteSubsidiaryManager
    init(
        localManager: any LocalSubsidiaryManager,
        remoteManager: any RemoteSubsidiaryManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func save(subsidiary: Subsidiary) async throws {
        try await self.remoteManager.save(subsidiary: subsidiary)
    }
    func initialDataExist() async throws -> Bool {
        return try await self.localManager.initialDataExist()
    }
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO] {
        return try await self.remoteManager.getSubsidiaryInvitations()
    }
    func revokeInvitations(invitationCic: String) async throws {
        return try await self.remoteManager.revokeInvitations(invitationCic: invitationCic)
    }
}
