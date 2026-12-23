import Foundation

nonisolated protocol GetProductsUseCase: Sendable {
    @concurrent func execute(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes, page: Int) async throws -> [Product]
    @concurrent func getProduct(productCic: String) async throws -> Product
    func watchProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes)
    throws -> AsyncThrowingStream<[Product], any Error>
}

nonisolated final class GetProductInteractor: GetProductsUseCase {
    private let productRepository: any ProductRepository
    
    init(
        productRepository: any ProductRepository
    ) {
        self.productRepository = productRepository
    }
    @concurrent func execute(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes, page: Int) async throws -> [Product] {
        guard page >= 1 else { return [] }
        return try await self.productRepository.getProducts(seachText: seachText, primaryOrder: primaryOrder, filterAttribute: filterAttribute, page: page, pageSize: 15)
    }
    @concurrent func getProduct(productCic: String) async throws -> Product {
        debugLogIsolation()
        return try await self.productRepository.getProduct(productCic: productCic)
    }
    func watchProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes)
    throws -> AsyncThrowingStream<[Product], any Error> {
        debugLogIsolation()
        return try self.productRepository.watchProducts(seachText: seachText, primaryOrder: primaryOrder, filterAttribute: filterAttribute)
    }
}

nonisolated func debugLogIsolation(
    _ name: String = #function,
    file: StaticString = #fileID,
    line: UInt = #line
) {
    if Thread.isMainThread {
        print("⚠️ [MainThread/MainActor] \(name) — \(file):\(line)")
    } else {
        print("✅ [Background] \(name) — \(file):\(line)")
    }
}
