import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated protocol RemoteSubsidiaryManager: Sendable {
    func save(subsidiary: Subsidiary) async throws
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO]
    func revokeInvitations(invitationCic: String) async throws
}

nonisolated final class RemoteSubsidiaryManagerImpl: RemoteSubsidiaryManager {
    let sessionConfig: SessionConfig
    init(
        sessionConfig: SessionConfig
    ) {
        self.sessionConfig = sessionConfig
    }
    func save(subsidiary: Subsidiary) async throws {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopCoreApiRequest.saveSubsidiary(
            subsidiary: subsidiary.toSubsidiaryDTO(),
            token: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
    func getSubsidiaryInvitations() async throws -> [InvitationClientDTO] {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopAuthApiRequest.getSubsidiaryInvitations(
            scopedToken: scopedToken.accessToken
        )
        return try await NetworkManager.shared.perform(request, decodeTo: [InvitationClientDTO].self)
    }
    func revokeInvitations(invitationCic: String) async throws {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopAuthApiRequest.revokeInvitations(
            invitationCic: invitationCic,
            scopedToken: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
}
