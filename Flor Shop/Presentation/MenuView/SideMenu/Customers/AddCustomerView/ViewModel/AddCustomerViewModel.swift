import Foundation
import Kingfisher
import _PhotosUI_SwiftUI

@Observable
final class AddCustomerViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    var fieldsAddCustomer: FieldsAddCustomer = FieldsAddCustomer()
    var isPresented: Bool = false
    var selectedImage: UIImage?
    var selectionImage: PhotosPickerItem? = nil {
        didSet{
            setImage(from: selectionImage)
        }
    }
    
    private let saveCustomerUseCase: any SaveCustomerUseCase
    private let saveImageUseCase: any SaveImageUseCase
    private let getCustomersUseCase: any GetCustomersUseCase
    
    init(
        saveCustomerUseCase: any SaveCustomerUseCase,
        saveImageUseCase: any SaveImageUseCase,
        getCustomersUseCase: any GetCustomersUseCase
    ) {
        self.saveCustomerUseCase = saveCustomerUseCase
        self.saveImageUseCase = saveImageUseCase
        self.getCustomersUseCase = getCustomersUseCase
    }
    private func setImage(from selection: PhotosPickerItem?) {
        guard let selection else {return}
        Task {
            do {
                let data = try await selection.loadTransferable(type: Data.self)
                guard let data, let uiImage = UIImage(data: data) else {
                    print("Imagen vacia")
                    return
                }
                let optimizedImage = try self.saveImageUseCase.getOptimizedImage(uiImage: uiImage)
                print("Se le asigno la imagen")
                self.fieldsAddCustomer.imageUrl = ""
                self.selectedImage = optimizedImage
            } catch {
                print("Error: \(error)")
            }
        }
    }
    func fieldsTrue() {
        print("All value true")
        fieldsAddCustomer.nameEdited = true
        fieldsAddCustomer.lastnameEdited = true
        fieldsAddCustomer.phoneNumberEdited = true
        //fieldsAddCustomer.dateLimitEdited = true
        fieldsAddCustomer.creditLimitEdited = true
    }
    func loadCustomer(customerCic: String?) async {
        guard let customerCic else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            try await fetchCustomer(customerCic: customerCic)
        } catch {
            guard !Task.isCancelled else { return }
            print("Error al cargar cliente: \(error.localizedDescription)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Ha ocurrido un error al cargar el cliente. Inténtalo más tarde.",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
    private func fetchCustomer(customerCic: String) async throws {
        guard let customer = await self.getCustomersUseCase.getCustomer(customerCic: customerCic) else { return }
        try await self.editCustomer(customer: customer)
    }
    func editCustomer(customer: Customer) async throws {
        if let imageUrlString = customer.imageUrl,
           let imageUrl = URL(string: imageUrlString) {
            do {
                let result = try await KingfisherManager.shared.retrieveImage(
                    with: imageUrl,
                    options: [.cacheMemoryOnly]
                )
                let optimizedImage = try self.saveImageUseCase.getOptimizedImage(uiImage: result.image)
                self.selectedImage = optimizedImage
            } catch {
                print("No se pudo cargar imagen, se ignora: \(error)")
            }
        }
        fieldsAddCustomer.imageUrl = customer.imageUrl
        fieldsAddCustomer.customerCic = customer.customerCic
        fieldsAddCustomer.name = customer.name
        fieldsAddCustomer.lastname = customer.lastName ?? ""
        fieldsAddCustomer.phoneNumber = customer.phoneNumber ?? ""
        fieldsAddCustomer.totalDebt = customer.totalDebt.cents
        fieldsAddCustomer.dateLimit = customer.dateLimit ?? Date()
        fieldsAddCustomer.firstDatePurchaseWithCredit = customer.firstDatePurchaseWithCredit
        fieldsAddCustomer.dateLimitFlag = customer.isDateLimitActive
        fieldsAddCustomer.creditLimitFlag = customer.isCreditLimitActive
        fieldsAddCustomer.creditDays = String(customer.creditDays)
        fieldsAddCustomer.creditScore = customer.creditScore
        fieldsAddCustomer.creditLimit = customer.creditLimit.cents
    }
    func addCustomer(back: @escaping () -> Void) async {
        do {
            try await saveCustomer()
            back()
        } catch {
            guard !Task.isCancelled else { return }
            print("Error al agregar cliente: \(error)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Ha ocurrido un error al guardar el cliente. Inténtalo más tarde.",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
    private func saveCustomer() async throws {
        fieldsTrue()
        guard let customer = try await createCustomer() else {
            print("No se pudo crear Cliente")
            throw LocalStorageError.saveFailed("No se pudo crear Cliente")
        }
        try await self.saveCustomerUseCase.execute(customer: customer)
        await releaseResources()
    }
    func createCustomer() async throws -> Customer? {
        if self.fieldsAddCustomer.imageUrl == "" && self.selectedImage != nil {
            try await self.saveSelectedImage()
        }
        guard let creditDaysInt = Int(fieldsAddCustomer.creditDays) else {
            print("Los valores no se pueden convertir correctamente")
            return nil
        }
        if isErrorsEmpty() {
            return Customer(
                id: UUID(),
                customerCic: fieldsAddCustomer.customerCic,
                isActive: fieldsAddCustomer.isActive,
                name: fieldsAddCustomer.name,
                lastName: fieldsAddCustomer.lastname,
                imageUrl: fieldsAddCustomer.imageUrl,
                creditLimit: Money(fieldsAddCustomer.creditLimit),
                creditDays: creditDaysInt,
                creditScore: fieldsAddCustomer.creditScore,
                dateLimit: fieldsAddCustomer.dateLimitFlag ? fieldsAddCustomer.dateLimit : nil,
                phoneNumber: fieldsAddCustomer.phoneNumber,
                lastDatePurchase: Date(),
                totalDebt: Money(fieldsAddCustomer.totalDebt),
                isCreditLimitActive: fieldsAddCustomer.creditLimitFlag,
                isDateLimitActive: fieldsAddCustomer.dateLimitFlag
            )
        } else {
            return nil
        }
    }
    func isErrorsEmpty() -> Bool {
        let isEmpty = self.fieldsAddCustomer.nameError.isEmpty &&
        self.fieldsAddCustomer.lastnameError.isEmpty &&
        self.fieldsAddCustomer.errorBD.isEmpty &&
        self.fieldsAddCustomer.creditDaysError.isEmpty &&
        self.fieldsAddCustomer.creditLimitError.isEmpty
        return isEmpty
    }
    func releaseResources() async {
        self.selectedImage = nil
        self.selectionImage = nil
        self.isPresented = false
        fieldsAddCustomer = FieldsAddCustomer()
    }
    private func saveSelectedImage() async throws {
        guard let selectedImage else { return }
        let imageUrl = try await self.saveImageUseCase.execute(uiImage: selectedImage)
        self.fieldsAddCustomer.imageUrl = imageUrl.absoluteString
    }
}

struct FieldsAddCustomer {
    var customerCic: String?
    var isActive: Bool = true
    var imageUrl: String?
    var isShowingPicker = false
    var name: String = ""
    var nameEdited: Bool = false
    var nameError: String {
        if name == "" && nameEdited {
            return "Nombre de cliente no válido"
        } else {
            return ""
        }
    }
    var lastname: String = ""
    var lastnameEdited: Bool = false
    var lastnameError: String {
        if lastname == "" && lastnameEdited {
            return "Apellido del cliente no válido"
        } else {
            return ""
        }
    }
    var phoneNumber: String = ""
    var phoneNumberEdited: Bool = false
    var totalDebt: Int = 0
    //TODO: Cambiar de Fecha a dias de Credito, luego calcular fecha
    var dateLimit: Date = Date()
    var firstDatePurchaseWithCredit: Date?
    var dateLimitString: String {
        if creditDaysError == "" {
            let calendar = Calendar.current
            if let futureDate = calendar.date(byAdding: .day, value: Int(creditDays) ?? 0, to: firstDatePurchaseWithCredit ?? Date()) {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd/MM/yyyy"
                let formattedDate = dateFormatter.string(from: futureDate)
                return formattedDate
            } else {
                return ""
            }
        } else {
            return ""
        }
    }
    //var dateLimitEdited: Bool = false
    var dateLimitFlag: Bool = false
    var creditDays: String = "30"
    var creditDaysEdited: Bool = false
    var creditDaysFlag: Bool = false
    var creditDaysError: String {
        guard let creditDaysInt = Int(creditDays) else {
            return "Debe ser número entero"
        }
        if creditDaysInt <= 0 && creditDaysEdited {
            return "Debe ser mayor a 0: \(creditDaysEdited)"
        } else {
            return ""
        }
    }
    var creditScore: Int = 50
    var creditLimit: Int = 10000
    var creditLimitEdited: Bool = false
    var creditLimitFlag: Bool = false
    var creditLimitError: String {
        if creditLimit <= 0 && creditLimitEdited {
            return "Debe ser mayor a 0: \(creditLimitEdited)"
        } else {
            return ""
        }
    }
    var errorBD: String = ""
}
