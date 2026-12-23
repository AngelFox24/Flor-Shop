import Foundation

nonisolated protocol EmptyCartUseCase: Sendable {
    @concurrent func execute() async throws
//    func createCartIfNotExists() async throws
}

nonisolated final class EmptyCartInteractor: EmptyCartUseCase {
    private let cartRepository: any CarRepository
    
    init(cartRepository: any CarRepository) {
        self.cartRepository = cartRepository
    }
    
    @concurrent func execute() async throws {
        try await self.cartRepository.emptyCart()
    }
    
//    func createCartIfNotExists() async throws {
//        try await self.cartRepository.createCartIfNotExists()
//    }
}
