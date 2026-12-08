import Foundation
import FlorShopDTOs

@MainActor
@Observable
final class PaymentViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    
    var cartCoreData: Car?
    var customerInCar: Customer?
    var paymentType: PaymentType = .cash
    var isLoading: Bool = false
    var disabled: Bool {
        cartCoreData == nil
    }
    var saveTransactionState: SaveTransaction = .none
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
    var totalDisplay: String {
        guard let car = cartCoreData else {
            return "0.00"
        }
        switch paymentType {
        case .cash:
            return car.totalRounded.solesString
        case .loan:
            return car.total.solesString
        }
    }
    //Use Cases
    private let cartUseCase: CartUseCase
    private let emptyCartUseCase: EmptyCartUseCase
    private let registerSaleUseCase: RegisterSaleUseCase
    private let getCustomersUseCase: GetCustomersUseCase
    
    init(
        registerSaleUseCase: RegisterSaleUseCase,
        cartUseCase: CartUseCase,
        emptyCartUseCase: EmptyCartUseCase,
        getCustomersUseCase: GetCustomersUseCase
    ) {
        self.registerSaleUseCase = registerSaleUseCase
        self.cartUseCase = cartUseCase
        self.emptyCartUseCase = emptyCartUseCase
        self.getCustomersUseCase = getCustomersUseCase
    }
    
    func fetchCart() async {
        do {
            self.cartCoreData = try await self.cartUseCase.getCart()
            await fechtCustomer()
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.dismissAlert()
            }))
            showAlert(alertInfo: alertInfo)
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
    func emptyCart() async throws {
        try await self.emptyCartUseCase.execute()
        await fetchCart()
    }
    
    private func clearView() {
        self.customerInCar = nil
        self.cartCoreData = nil
    }
    
    func registerSale() async {
        do {
            guard let cart = cartCoreData else {
                throw PresentationError.imcompleteFields("El carrito no existe en la BD")
            }
            guard !cart.cartDetails.isEmpty else {
                throw PresentationError.imcompleteFields("El carrito esta vacío")
            }
            try Task.checkCancellation()
            try await self.registerSaleUseCase.execute(cart: cart, paymentType: paymentType, customerCic: customerInCar?.customerCic)
            self.clearView()
            try await self.cartUseCase.setCustomerInCart(customerCic: nil)
        } catch {
            print("Error: \(error.localizedDescription)")
            let alertInfo = AlertInfo(tittle: "Error", message: error.localizedDescription, mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                self?.dismissAlert()
            }))
            showAlert(alertInfo: alertInfo)
        }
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
}
