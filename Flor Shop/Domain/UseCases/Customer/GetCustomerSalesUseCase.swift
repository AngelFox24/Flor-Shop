import Foundation

nonisolated protocol GetCustomerSalesUseCase: Sendable {
    @concurrent func execute(customerCic: String, page: Int) async -> [SaleDetail]
}

nonisolated final class GetCustomerSalesInteractor: GetCustomerSalesUseCase {
    private let customerRepository: any CustomerRepository
    
    init(customerRepository: any CustomerRepository) {
        self.customerRepository = customerRepository
    }
    
    @concurrent func execute(customerCic: String, page: Int) async -> [SaleDetail] {
        do {
            return try await self.customerRepository.getSalesDetailHistory(customerCic: customerCic, page: page, pageSize: 20)
        } catch {
            print("[GetCustomerSalesInteractor] Error: \(error)")
            return []
        }
    }
}
