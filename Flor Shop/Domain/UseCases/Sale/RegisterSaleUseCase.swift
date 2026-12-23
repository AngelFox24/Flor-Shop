import Foundation
import FlorShopDTOs

nonisolated protocol RegisterSaleUseCase: Sendable {
    @concurrent func execute(cart: Car, paymentType: PaymentType, customerCic: String?) async throws
}

nonisolated final class RegisterSaleInteractor: RegisterSaleUseCase {
    private let saleRepository: any SaleRepository
    
    init(
        saleRepository: any SaleRepository
    ) {
        self.saleRepository = saleRepository
    }
    
    @concurrent func execute(cart: Car, paymentType: PaymentType, customerCic: String?) async throws {
        try await self.saleRepository.registerSale(cart: cart, paymentType: paymentType, customerCic: customerCic)
    }
}
