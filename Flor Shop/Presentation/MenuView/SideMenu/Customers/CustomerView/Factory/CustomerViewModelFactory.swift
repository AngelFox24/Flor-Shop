import Foundation

@MainActor
struct CustomerViewModelFactory {
    static func getCustomerViewModelFactory(sessionContainer: SessionContainer) -> CustomerViewModel {
        return CustomerViewModel(
            getCustomersUseCase: getCustomersUseCase(sessionContainer: sessionContainer),
            cartUseCase: getCartUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getCustomersUseCase(sessionContainer: SessionContainer) -> GetCustomersUseCase {
        return GetCustomersInteractor(
            customerRepository: sessionContainer.customerRepository
        )
    }
    static private func getCartUseCase(sessionContainer: SessionContainer) -> CartUseCase {
        return CartInteractor(
            cartRepository: sessionContainer.cartRepository
        )
    }
}
