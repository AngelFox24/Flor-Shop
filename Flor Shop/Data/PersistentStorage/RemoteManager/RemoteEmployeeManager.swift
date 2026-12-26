import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated protocol RemoteEmployeeManager: Sendable {
    func save(employee: Employee) async throws
    func invite(email: String, roleCic: String) async throws
}

nonisolated final class RemoteEmployeeManagerImpl: RemoteEmployeeManager {
    let sessionConfig: SessionConfig
    init(
        sessionConfig: SessionConfig
    ) {
        self.sessionConfig = sessionConfig
    }
    func save(employee: Employee) async throws {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopCoreApiRequest.saveEmployee(
            employee: employee.toEmployeeDTO(),
            token: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
    func invite(email: String, roleCic: String) async throws {
        let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic))
        let request = FlorShopAuthApiRequest.registerInvitation(request: InvitationRequest(email: email, roleCic: roleCic), scopedToken: scopedToken.accessToken)
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
}
