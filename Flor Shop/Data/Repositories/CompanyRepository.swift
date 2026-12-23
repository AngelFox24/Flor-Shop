import Foundation
import FlorShopDTOs

nonisolated protocol CompanyRepository: Sendable {
    func save(company: Company) async throws
    func initialData() async throws
}

nonisolated final class CompanyRepositoryImpl: CompanyRepository {
    let remoteManager: any RemoteCompanyManager
    init(
        remoteManager: any RemoteCompanyManager
    ) {
        self.remoteManager = remoteManager
    }
    func save(company: Company) async throws {
        try await self.remoteManager.save(company: company)
    }
    func initialData() async throws {
        try await self.remoteManager.initialData()
    }
}
