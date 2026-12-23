import Foundation
import FlorShopDTOs

nonisolated enum RepositoryError: Error, Sendable {
    case syncFailed(String)
    case invalidFields(String)
}

nonisolated protocol ProductRepository: Sendable {
    func save(product: Product) async throws
    func getProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes, page: Int, pageSize: Int) async throws -> [Product]
    func getProduct(productCic: String) async throws -> Product
    func watchProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes)
    throws -> AsyncThrowingStream<[Product], any Error>
}

nonisolated public final class ProductRepositoryImpl: ProductRepository {
    let localManager: any LocalProductManager
    let remoteManager: any RemoteProductManager
    init(
        localManager: any LocalProductManager,
        remoteManager: any RemoteProductManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func save(product: Product) async throws {
        try await self.remoteManager.save(product: product)
    }
    func getProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes, page: Int, pageSize: Int) async throws -> [Product] {
        return try await localManager.getProducts(seachText: seachText, primaryOrder: primaryOrder, filterAttribute: filterAttribute, page: page, pageSize: pageSize)
    }
    func getProduct(productCic: String) async throws -> Product {
        debugLogIsolation()
        return try await localManager.getProduct(productCic: productCic)
    }
    func watchProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes)
    throws -> AsyncThrowingStream<[Product], any Error> {
        return try self.localManager.watchProducts(seachText: seachText, primaryOrder: primaryOrder, filterAttribute: filterAttribute)
    }
}
