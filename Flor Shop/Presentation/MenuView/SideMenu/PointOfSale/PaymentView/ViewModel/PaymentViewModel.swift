import Foundation
import FlorShopDTOs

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
    private let cartUseCase: any CartUseCase
    private let emptyCartUseCase: any EmptyCartUseCase
    private let registerSaleUseCase: any RegisterSaleUseCase
    private let getCustomersUseCase: any GetCustomersUseCase
    
    init(
        registerSaleUseCase: any RegisterSaleUseCase,
        cartUseCase: any CartUseCase,
        emptyCartUseCase: any EmptyCartUseCase,
        getCustomersUseCase: any GetCustomersUseCase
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
                throw AppError.clientBusiness(
                    .invalidRequest,
                    userMessage: "El carrito no existe en la BD",
                    technicalMessage: "El carrito no existe en la BD"
                )
            }
            guard !cart.cartDetails.isEmpty else {
                throw AppError.clientBusiness(
                    .invalidRequest,
                    userMessage: "El carrito esta vacío",
                    technicalMessage: "El carrito esta vacío"
                )
            }
            try Task.checkCancellation()
            try await self.registerSaleUseCase.execute(cart: cart, paymentType: paymentType, customerCic: customerInCar?.customerCic)
            self.clearView()
            try await self.cartUseCase.setCustomerInCart(customerCic: nil)
        } catch {
            await handle(error)
        }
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
}
