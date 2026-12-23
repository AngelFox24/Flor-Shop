import Foundation

nonisolated protocol DeleteCartDetailUseCase: Sendable {
    @concurrent func execute(cartDetailId: UUID) async throws
}

nonisolated final class DeleteCartDetailInteractor: DeleteCartDetailUseCase {
    private let cartRepository: any CarRepository
    
    init(cartRepository: any CarRepository) {
        self.cartRepository = cartRepository
    }
    
    @concurrent func execute(cartDetailId: UUID) async throws {
        try await self.cartRepository.deleteCartDetail(cartDetailId: cartDetailId)
    }
}
