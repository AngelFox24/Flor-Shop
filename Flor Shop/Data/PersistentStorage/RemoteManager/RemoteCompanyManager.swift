import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated protocol RemoteCompanyManager: Sendable {
    func save(company: Company) async throws
    func initialData() async throws
}

nonisolated final class RemoteCompanyManagerImpl: RemoteCompanyManager {
    let sessionConfig: SessionConfig
    init(
        sessionConfig: SessionConfig
    ) {
        self.sessionConfig = sessionConfig
    }
    func save(company: Company) async throws {
        guard let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic)) else {
            throw LocalStorageError.invalidInput("[RemoteCompanyManagerImpl] refreshToken is nil")
        }
        let request = FlorShopCoreApiRequest.saveCompany(
            company: company.toCompanyDTO(),
            token: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
    func initialData() async throws {
        guard let scopedToken = try await TokenManager.shared.getToken(identifier: .scopedToken(subsidiaryCic: self.sessionConfig.subsidiaryCic)) else {
            throw LocalStorageError.invalidInput("[RemoteCompanyManagerImpl] refreshToken is nil")
        }
        let request = FlorShopCoreApiRequest.register(
            token: scopedToken.accessToken
        )
        let _: DefaultResponse = try await NetworkManager.shared.perform(request, decodeTo: DefaultResponse.self)
    }
}
