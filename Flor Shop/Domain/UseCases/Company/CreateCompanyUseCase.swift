import Foundation

nonisolated protocol CreateCompanyUseCase: Sendable {
    @concurrent func execute(company: Company) async throws
}

nonisolated final class CreateCompanyInteractor: CreateCompanyUseCase {
    private let companyRepository: any CompanyRepository
    
    init(companyRepository: any CompanyRepository) {
        self.companyRepository = companyRepository
    }
    
    @concurrent func execute(company: Company) async throws {
        try await self.companyRepository.save(company: company)
    }
}
