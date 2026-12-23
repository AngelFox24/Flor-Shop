import Foundation

nonisolated protocol CartUseCase: Sendable {
    @concurrent func getCart() async throws -> Car
    @concurrent func setCustomerInCart(customerCic: String?) async throws
}

nonisolated final class CartInteractor: CartUseCase {
    private let cartRepository: any CarRepository
    
    init(cartRepository: any CarRepository) {
        self.cartRepository = cartRepository
    }
    
    @concurrent func getCart() async throws -> Car {
        return try await self.cartRepository.getCart()
    }
    
    @concurrent func setCustomerInCart(customerCic: String?) async throws {
        return try await self.cartRepository.setCustomerInCart(customerCic: customerCic)
    }
}
