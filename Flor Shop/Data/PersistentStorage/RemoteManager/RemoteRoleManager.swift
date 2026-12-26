import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated protocol RemoteRoleManager: Sendable {
    func save(dto: RoleServerDTO) async throws
}

nonisolated final class RemoteRoleManagerImpl: RemoteRoleManager {
    let sessionConfig: SessionConfig
    init(
        sessionConfig: SessionConfig
    ) {
        self.sessionConfig = sessionConfig
    }
    func save(dto: RoleServerDTO) async throws {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopAuthApiRequest.saveRole(
            dto: dto,
            scopedToken: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
}
