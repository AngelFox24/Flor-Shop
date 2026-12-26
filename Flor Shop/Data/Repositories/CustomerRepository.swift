import Foundation
import FlorShopDTOs

nonisolated protocol CustomerRepository: Sendable {
    func save(customer: Customer) async throws
    func payClientTotalDebt(customer: Customer) async throws -> Bool
    func getCustomers(seachText: String, order: CustomerOrder, filter: CustomerFilterAttributes, page: Int, pageSize: Int) async throws -> [Customer]
    func getSalesDetailHistory(customerCic: String, page: Int, pageSize: Int) async throws -> [SaleDetail]
    func getCustomer(customerCic: String) async throws -> Customer?
}

nonisolated final class CustomerRepositoryImpl: CustomerRepository {
    let localManager: any LocalCustomerManager
    let remoteManager: any RemoteCustomerManager
    init(
        localManager: any LocalCustomerManager,
        remoteManager: any RemoteCustomerManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func payClientTotalDebt(customer: Customer) async throws -> Bool {
        guard let customerCic = customer.customerCic else {
            throw AppError.clientBusiness(.invalidRequest, technicalMessage: "El cliente no tiene CIC")
        }
        let change = try await self.remoteManager.payDebt(customerCic: customerCic, amount: customer.totalDebt.cents)
        //TODO: Improve error throwing
        if change != 0 {
            throw AppError.clientBusiness(
                .customerChangePending,
                userMessage: "Quedo vuelto para el cliente: \(Money(change).solesString)",
                technicalMessage: "Quedo vuelto para el cliente: \(Money(change).solesString)"
            )
        } else {
            return true
        }
    }
    func save(customer: Customer) async throws {
        try await self.remoteManager.save(customer: customer)
    }
    func getCustomers(seachText: String, order: CustomerOrder, filter: CustomerFilterAttributes, page: Int, pageSize: Int) async throws -> [Customer] {
        return try await self.localManager.getCustomers(seachText: seachText, order: order, filter: filter, page: page, pageSize: pageSize)
    }
    func getSalesDetailHistory(customerCic: String, page: Int, pageSize: Int) async throws -> [SaleDetail] {
        return try await self.localManager.getSalesDetailHistory(customerCic: customerCic, page: page, pageSize: pageSize)
    }
    func getCustomer(customerCic: String) async throws -> Customer? {
        return try await self.localManager.getCustomer(customerCic: customerCic)
    }
}
