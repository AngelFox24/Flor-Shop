import Foundation

struct PaymentViewModelFactory {
    static func getPaymentViewModel(sessionContainer: SessionContainer) -> PaymentViewModel {
        return PaymentViewModel(
            registerSaleUseCase: getRegisterSaleUseCase(sessionContainer: sessionContainer),
            cartUseCase: getCartUseCase(sessionContainer: sessionContainer),
            emptyCartUseCase: getEmptyCartUseCase(sessionContainer: sessionContainer),
            getCustomersUseCase: getRegisterSaleUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getCartUseCase(sessionContainer: SessionContainer) -> any CartUseCase {
        return CartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getEmptyCartUseCase(sessionContainer: SessionContainer) -> any EmptyCartUseCase {
        return EmptyCartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getRegisterSaleUseCase(sessionContainer: SessionContainer) -> any RegisterSaleUseCase {
        return RegisterSaleInteractor(saleRepository: sessionContainer.salesRepository)
    }
    static private func getRegisterSaleUseCase(sessionContainer: SessionContainer) -> any GetCustomersUseCase {
        return GetCustomersInteractor(customerRepository: sessionContainer.customerRepository)
    }
}
