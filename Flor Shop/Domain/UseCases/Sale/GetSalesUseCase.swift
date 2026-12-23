import Foundation

nonisolated protocol GetSalesUseCase: Sendable {
    @concurrent func getSalesAmount(date: Date, interval: SalesDateInterval) async throws -> Money
    @concurrent func getCostAmount(date: Date, interval: SalesDateInterval) async throws -> Money
    @concurrent func getRevenueAmount(date: Date, interval: SalesDateInterval) async throws -> Money
}

nonisolated final class GetSalesInteractor: GetSalesUseCase {
    
    private let saleRepository: any SaleRepository
    
    init(saleRepository: any SaleRepository) {
        self.saleRepository = saleRepository
    }
    
    @concurrent func getSalesAmount(date: Date, interval: SalesDateInterval) async throws -> Money {
        return try await self.saleRepository.getSalesAmount(date: date, interval: interval)
    }
    @concurrent func getCostAmount(date: Date, interval: SalesDateInterval) async throws -> Money {
        return try await self.saleRepository.getCostAmount(date: date, interval: interval)
    }
    @concurrent func getRevenueAmount(date: Date, interval: SalesDateInterval) async throws -> Money {
        return try await self.saleRepository.getRevenueAmount(date: date, interval: interval)
    }
}
