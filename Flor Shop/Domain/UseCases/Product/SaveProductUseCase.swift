import Foundation

nonisolated protocol SaveProductUseCase: Sendable {
    @concurrent func execute(product: Product) async throws
}
nonisolated final class SaveProductInteractor: SaveProductUseCase {
    private let productRepository: any ProductRepository
    private let imageRepository: any ImageRepository
    init(
        productRepository: any ProductRepository,
        imageRepository: any ImageRepository
    ) {
        self.productRepository = productRepository
        self.imageRepository = imageRepository
    }
    @concurrent func execute(product: Product) async throws {
        try await self.productRepository.save(product: product)
    }
}
