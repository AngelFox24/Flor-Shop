import Foundation

nonisolated protocol GetCustomersUseCase: Sendable {
    @concurrent func execute(seachText: String, order: CustomerOrder, filter: CustomerFilterAttributes, page: Int) async -> [Customer]
    @concurrent func getCustomer(customerCic: String) async -> Customer?
}

nonisolated final class GetCustomersInteractor: GetCustomersUseCase {
    private let customerRepository: any CustomerRepository
    
    init(customerRepository: any CustomerRepository) {
        self.customerRepository = customerRepository
    }
    
    @concurrent func execute(seachText: String, order: CustomerOrder, filter: CustomerFilterAttributes, page: Int) async -> [Customer] {
        do {
            return try await self.customerRepository.getCustomers(seachText: seachText, order: order, filter: filter, page: page, pageSize: 20)
        } catch {
            if let appError = ErrorMapper.map(error, function: #function) {
                AppLogger.log(appError, context: "\(GetCustomersInteractor.self)")
            }
            return []
        }
    }
    
    @concurrent func getCustomer(customerCic: String) async -> Customer? {
        do {
            return try await self.customerRepository.getCustomer(customerCic: customerCic)
        } catch {
            if let appError = ErrorMapper.map(error, function: #function) {
                AppLogger.log(appError, context: "\(GetCustomersInteractor.self)")
            }
            return nil
        }
    }
}
