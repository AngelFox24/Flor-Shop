import Foundation

protocol CartUseCase {
    func getCart() async throws -> Car
    func setCustomerInCart(customerCic: String?) async throws
}

final class CartInteractor: CartUseCase {
    private let cartRepository: CarRepository
    
    init(cartRepository: CarRepository) {
        self.cartRepository = cartRepository
    }
    
    func getCart() async throws -> Car {
        return try await self.cartRepository.getCart()
    }
    
    func setCustomerInCart(customerCic: String?) async throws {
        return try await self.cartRepository.setCustomerInCart(customerCic: customerCic)
    }
}
