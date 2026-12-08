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
    private let cartUseCase: CartUseCase
    private let deleteCartDetailUseCase: DeleteCartDetailUseCase
    private let addProductoToCartUseCase: AddProductoToCartUseCase
    private let emptyCartUseCase: EmptyCartUseCase
    private let changeProductAmountInCartUseCase: ChangeProductAmountInCartUseCase
    private let getCustomersUseCase: GetCustomersUseCase
    
    init(
        cartUseCase: CartUseCase,
        deleteCartDetailUseCase: DeleteCartDetailUseCase,
        addProductoToCartUseCase: AddProductoToCartUseCase,
        emptyCartUseCase: EmptyCartUseCase,
        changeProductAmountInCartUseCase: ChangeProductAmountInCartUseCase,
        getCustomersUseCase: GetCustomersUseCase
    ) {
        self.cartUseCase = cartUseCase
        self.deleteCartDetailUseCase = deleteCartDetailUseCase
        self.addProductoToCartUseCase = addProductoToCartUseCase
        self.emptyCartUseCase = emptyCartUseCase
        self.changeProductAmountInCartUseCase = changeProductAmountInCartUseCase
        self.getCustomersUseCase = getCustomersUseCase
    }
    
    // MARK: CRUD Core Data
    @MainActor
    func fetchCart() async {
        do {
            self.cartCoreData = try await self.cartUseCase.getCart()
            print("When fecthing cart, totalInCart: \(self.cartCoreData?.total.cents ?? 0)")
            await fechtCustomer()
        } catch {
            print("Error: \(error.localizedDescription)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: error.localizedDescription,
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
    func fechtCustomer() async {
        let customerInCar: Customer?
        if let customerCic = cartCoreData?.customerCic {
            customerInCar = await self.getCustomersUseCase.getCustomer(customerCic: customerCic)
        } else {
            customerInCar = nil
        }
        await MainActor.run {
            self.customerInCar = customerInCar
        }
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
                print("Error: \(error.localizedDescription)")
                showAlert(alertInfo: AlertInfo(
                    tittle: "Error",
                    message: error.localizedDescription,
                    mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self = self] in
                        self?.dismissAlert()
                    })
                ))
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
