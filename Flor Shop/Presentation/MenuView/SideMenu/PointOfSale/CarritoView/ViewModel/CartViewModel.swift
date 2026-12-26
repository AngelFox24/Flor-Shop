import Foundation
import FlorShopDTOs

@Observable
final class CartViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    
    var cartCoreData: Car?
    var customerInCar: Customer?
    var paymentType: PaymentType = .cash
    
    var paymentTypes: [PaymentType] {
        guard let customer = customerInCar else {
            return [.cash]
        }
        if customer.isCreditLimitActive || customer.isDateLimitActive {
            return PaymentType.allCases
        } else {
            return [.cash]
        }
    }
    private let cartUseCase: any CartUseCase
    private let deleteCartDetailUseCase: any DeleteCartDetailUseCase
    private let addProductoToCartUseCase: any AddProductoToCartUseCase
    private let emptyCartUseCase: any EmptyCartUseCase
    private let changeProductAmountInCartUseCase: any ChangeProductAmountInCartUseCase
    private let getCustomersUseCase: any GetCustomersUseCase
    
    init(
        cartUseCase: any CartUseCase,
        deleteCartDetailUseCase: any DeleteCartDetailUseCase,
        addProductoToCartUseCase: any AddProductoToCartUseCase,
        emptyCartUseCase: any EmptyCartUseCase,
        changeProductAmountInCartUseCase: any ChangeProductAmountInCartUseCase,
        getCustomersUseCase: any GetCustomersUseCase
    ) {
        self.cartUseCase = cartUseCase
        self.deleteCartDetailUseCase = deleteCartDetailUseCase
        self.addProductoToCartUseCase = addProductoToCartUseCase
        self.emptyCartUseCase = emptyCartUseCase
        self.changeProductAmountInCartUseCase = changeProductAmountInCartUseCase
        self.getCustomersUseCase = getCustomersUseCase
    }
    
    // MARK: CRUD Core Data
    func fetchCart() async {
        do {
            self.cartCoreData = try await self.cartUseCase.getCart()
            print("When fecthing cart, totalInCart: \(self.cartCoreData?.total.cents ?? 0)")
            await fechtCustomer()
        } catch {
            await handle(error)
        }
    }
    func fechtCustomer() async {
        let customerInCar: Customer?
        if let customerCic = cartCoreData?.customerCic {
            customerInCar = await self.getCustomersUseCase.getCustomer(customerCic: customerCic)
        } else {
            customerInCar = nil
        }
        self.customerInCar = customerInCar
    }
    func stepProductAmount(cartDetailId: UUID, type: TypeOfVariation) async throws {
        try await self.changeProductAmountInCartUseCase.stepProductAmount(cartDetailId: cartDetailId, type: type)
    }
    func deleteCartDetail(cartDetailId: UUID) async throws {
        try await self.deleteCartDetailUseCase.execute(cartDetailId: cartDetailId)
    }
    func addProductInCart(barcode: String) async throws {
        try await self.addProductoToCartUseCase.execute(barcode: barcode)
    }
    func addProductInCart(barcode: String, overlayViewModel: OverlayViewModel) {
        let loadingId = overlayViewModel.showLoading(origin: "[SaleListProductView]")
        Task { [self] in
            do {
                try await self.addProductInCart(barcode: barcode)
                await self.fetchCart()
                overlayViewModel.endLoading(id: loadingId, origin: "[SaleListProductView]")
            } catch {
                overlayViewModel.endLoading(id: loadingId, origin: "[SaleListProductView]")
                guard !Task.isCancelled else { return }
                await self.handle(error)
            }
        }
    }
    func deleteCartDetailAndRefresh(cartDetailId: UUID) {
        Task {
            do {
                try await self.deleteCartDetail(cartDetailId: cartDetailId)
                await self.fetchCart()
            } catch {
                await self.handle(error)
            }
        }
    }
    func decreceProductAmount(cartDetailId: UUID) {
        Task {
            do {
                try await self.stepProductAmount(cartDetailId: cartDetailId, type: .decrease)
                await self.fetchCart()
            } catch {
                await self.handle(error)
            }
        }
    }
    func increaceProductAmount(cartDetailId: UUID) {
        Task {
            do {
                try await self.stepProductAmount(cartDetailId: cartDetailId, type: .increase)
                await self.fetchCart()
            } catch {
                await self.handle(error)
            }
        }
    }
    func editProductAmount(cartDetailId: UUID, newAmount: Int, overlayViewModel: OverlayViewModel) {
        let loadingId = overlayViewModel.showLoading(origin: "[ListCartController]")
        Task { [self] in
            do {
                try await self.changeProductAmount(cartDetailId: cartDetailId, amount: newAmount)
                await self.fetchCart()
                overlayViewModel.endLoading(id: loadingId, origin: "[ListCartController]")
            } catch {
                overlayViewModel.endLoading(id: loadingId, origin: "[ListCartController]")
                guard !Task.isCancelled else { return }
                await self.handle(error)
            }
        }
    }
    func showEditAmountView(
        cartDetailId: UUID,
        productName: String,
        imageUrl: String?,
        unitType: UnitType,
        initialAmount: Int,
        overlayViewModel: OverlayViewModel
    ) {
        overlayViewModel.showEditAmountView(
            imageUrl: imageUrl,
            confirm: EditAction(title: productName) { [weak self] amount in
                Task {
                    self?.editProductAmount(
                        cartDetailId: cartDetailId,
                        newAmount: amount,
                        overlayViewModel: overlayViewModel
                    )
                }
            },
            type: unitType,
            initialAmount: initialAmount
        )
    }
    func emptyCart() async throws {
        try await self.emptyCartUseCase.execute()
        await fetchCart()
    }
    func changeProductAmount(cartDetailId: UUID, amount: Int) async throws {
        print("CartViewModel: changeProductAmount")
        try await self.changeProductAmountInCartUseCase.execute(cartDetailId: cartDetailId, amount: amount)
    }
    func unlinkClient() {
        Task {
            guard let _ = customerInCar else { return }
            do {
                try await self.cartUseCase.setCustomerInCart(customerCic: nil)
                await fetchCart()
            } catch {
                await self.handle(error)
            }
        }
    }
    func releaseResources() {
        self.cartCoreData = nil
        self.paymentType = .cash
    }
    func releaseCustomer() {
        self.customerInCar = nil
    }
}
