import Foundation

nonisolated protocol AddProductoToCartUseCase: Sendable {
    @concurrent func execute(productCic: String) async throws
    @concurrent func execute(barcode: String) async throws
    @concurrent func getCartQuantity() async throws -> Int
}

nonisolated final class AddProductoToCartInteractor: AddProductoToCartUseCase {
    private let cartRepository: any CarRepository
    
    init(cartRepository: any CarRepository) {
        self.cartRepository = cartRepository
    }
    
    @concurrent func execute(productCic: String) async throws {
        try await self.cartRepository.addProductoToCarrito(productCic: productCic)
    }
    
    @concurrent func execute(barcode: String) async throws {
        try await self.cartRepository.addProductWithBarcode(barcode: barcode)
    }
    
    @concurrent func getCartQuantity() async throws -> Int {
        return try await self.cartRepository.getCartQuantity()
    }
}
