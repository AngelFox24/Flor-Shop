import Foundation

struct CartViewModelFactory {
    static func getCartViewModel(sessionContainer: SessionContainer) -> CartViewModel {
        return CartViewModel(
            cartUseCase: getCartUseCase(sessionContainer: sessionContainer),
            deleteCartDetailUseCase: getDeleteCartDetailUseCase(sessionContainer: sessionContainer),
            addProductoToCartUseCase: getAddProductoToCartUseCase(sessionContainer: sessionContainer),
            emptyCartUseCase: getEmptyCartUseCase(sessionContainer: sessionContainer),
            changeProductAmountInCartUseCase: getChangeProductAmountInCartUseCase(sessionContainer: sessionContainer),
            getCustomersUseCase: getCustomersUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getCartUseCase(sessionContainer: SessionContainer) -> any CartUseCase {
        return CartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getDeleteCartDetailUseCase(sessionContainer: SessionContainer) -> any DeleteCartDetailUseCase {
        return DeleteCartDetailInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getAddProductoToCartUseCase(sessionContainer: SessionContainer) -> any AddProductoToCartUseCase {
        return AddProductoToCartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getEmptyCartUseCase(sessionContainer: SessionContainer) -> any EmptyCartUseCase {
        return EmptyCartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getChangeProductAmountInCartUseCase(sessionContainer: SessionContainer) -> any ChangeProductAmountInCartUseCase {
        return ChangeProductAmountInCartInteractor(cartRepository: sessionContainer.cartRepository)
    }
    static private func getCustomersUseCase(sessionContainer: SessionContainer) -> any GetCustomersUseCase {
        return GetCustomersInteractor(customerRepository: sessionContainer.customerRepository)
    }
}
