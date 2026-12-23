import Foundation
import FlorShopDTOs

@Observable
final class PaymentCustomerViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    var customer: Customer?
    var paymentType: PaymentType = .cash
    let paymentTypes: [PaymentType] = [.cash]
    private let getCustomersUseCase: any GetCustomersUseCase
    private let payClientDebtUseCase: any PayClientDebtUseCase
    
    init(
        getCustomersUseCase: any GetCustomersUseCase,
        payClientDebtUseCase: any PayClientDebtUseCase
    ) {
        self.getCustomersUseCase = getCustomersUseCase
        self.payClientDebtUseCase = payClientDebtUseCase
    }
    func updateUI(customerCic: String) async {
        let customer = await self.getCustomersUseCase.getCustomer(customerCic: customerCic)
        self.customer = customer
    }
    func payCustomerTotalDebd() async throws {
        guard let customer else {
            return
        }
        let _ = try await self.payClientDebtUseCase.total(customer: customer)
    }
    func payCustomerTotalDebd(back: @escaping () -> Void) async {
        do {
            try await payCustomerTotalDebd()
            back()
        } catch {
            guard !Task.isCancelled else { return }
            print("Error al registrar la venta: \(error.localizedDescription)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Ha ocurrido un error al pagar la deuda. Inténtalo más tarde.",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
}
