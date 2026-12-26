import Foundation

nonisolated protocol GetSalesDetailsUseCase: Sendable {
    @concurrent func execute(page: Int, sale: Sale?, date: Date, interval: SalesDateInterval, order: SalesOrder, grouper: SalesGrouperAttributes) async -> [SaleDetail]
}

nonisolated final class GetSalesDetailsInteractor: GetSalesDetailsUseCase {
    private let saleRepository: any SaleRepository
    
    init(saleRepository: any SaleRepository) {
        self.saleRepository = saleRepository
    }
    
    @concurrent func execute(page: Int, sale: Sale? = nil, date: Date, interval: SalesDateInterval, order: SalesOrder, grouper: SalesGrouperAttributes) async -> [SaleDetail] {
        do {
            switch grouper {
            case .historic:
                return try await self.saleRepository.getSalesDetailsHistoric(page: page, pageSize: 20, sale: sale, date: date, interval: interval, order: order, grouper: grouper)
            case .byProduct:
                return try await self.saleRepository.getSalesDetailsGroupedByProduct(page: page, pageSize: 20, sale: sale, date: date, interval: interval, order: order, grouper: grouper)
            case .byCustomer:
                return try await self.saleRepository.getSalesDetailsGroupedByCustomer(page: page, pageSize: 20, sale: sale, date: date, interval: interval, order: order, grouper: grouper)
            }
        } catch {
            if let appError = ErrorMapper.map(error, function: #function) {
                AppLogger.log(appError, context: "\(GetSalesDetailsInteractor.self)")
            }
            return []
        }
    }
}
