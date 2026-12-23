import Foundation

nonisolated protocol PayClientDebtUseCase: Sendable {
    @concurrent func total(customer: Customer) async throws -> Bool
}

nonisolated final class PayClientDebtInteractor: PayClientDebtUseCase {
    private let customerRepository: any CustomerRepository
    
    init(
        customerRepository: any CustomerRepository
    ) {
        self.customerRepository = customerRepository
    }
    
    @concurrent func total(customer: Customer) async throws -> Bool {
        try await customerRepository.payClientTotalDebt(customer: customer)
    }
}

