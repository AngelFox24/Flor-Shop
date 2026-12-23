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
        guard let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic)) else {
            throw LocalStorageError.invalidInput("[RemoteEmployeeManagerImpl] Scoped token is invalid")
        }
        let request = FlorShopCoreApiRequest.saveEmployee(
            employee: employee.toEmployeeDTO(),
            token: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
    func invite(email: String, roleCic: String) async throws {
        guard let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic)) else {
            throw LocalStorageError.invalidInput("[RemoteEmployeeManagerImpl] Scoped token is invalid")
        }
        let request = FlorShopAuthApiRequest.registerInvitation(request: InvitationRequest(email: email, roleCic: roleCic), scopedToken: scopedToken.accessToken)
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
}
