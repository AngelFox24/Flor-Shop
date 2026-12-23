import Foundation

nonisolated protocol ChangeProductAmountInCartUseCase: Sendable {
    @concurrent func execute(cartDetailId: UUID, amount: Int) async throws
    @concurrent func stepProductAmount(cartDetailId: UUID, type: TypeOfVariation) async throws
}

nonisolated final class ChangeProductAmountInCartInteractor: ChangeProductAmountInCartUseCase {
    private let cartRepository: any CarRepository
    
    init(cartRepository: any CarRepository) {
        self.cartRepository = cartRepository
    }
    
    @concurrent func execute(cartDetailId: UUID, amount: Int) async throws {
        print("ChangeProductAmountInCartUseCase: execute")
        if amount == 0 {
            try await self.cartRepository.deleteCartDetail(cartDetailId: cartDetailId)
        } else {
            try await self.cartRepository.changeProductAmountInCartDetail(cartDetailId: cartDetailId, amount: amount)
        }
    }
    
    @concurrent func stepProductAmount(cartDetailId: UUID, type: TypeOfVariation) async throws {
        try await self.cartRepository.stepProductAmountInCartDetail(cartDetailId: cartDetailId, type: type)
    }
}
