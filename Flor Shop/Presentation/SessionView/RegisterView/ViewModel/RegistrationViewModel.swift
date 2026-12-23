import Foundation
import FlorShopDTOs

@MainActor
@Observable
final class RegistrationViewModel: AlertPresenting, SaveTransactionHandling {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var saveTransactionState: SaveTransaction = .none
    var registrationFields: RegistrationFields = RegistrationFields()
    //Use Cases
    func fieldsTrue() {
        registrationFields.companyNameEdited = true
        registrationFields.companyRUCEdited = true
    }
    func registerUser(authProvider: AuthProvider, token: String) async throws -> RegisterStuffs {
        let newCompany = Company(
            id: UUID(),
            companyCic: nil,
            companyName: registrationFields.companyName,
            ruc: registrationFields.companyRUC
        )
//        let newSubsidiaryImage = ImageUrl(
//            id: UUID(),
//            imageUrl: "",
//            imageHash: "",
//            createdAt: Date(),
//            updatedAt: Date()
//        )
        let newSubsidiary = Subsidiary(
            id: UUID(),
            subsidiaryCic: nil,
            name: registrationFields.companyName,
            imageUrl: nil
        )
        return RegisterStuffs(
            company: newCompany,
            subsidiary: newSubsidiary,
            roleCic: UUID().uuidString, //TODO: Complete this
            authProvider: authProvider,
            token: token
        )
    }
    func registerUser(authProvider: AuthProvider, token: String, sessionManager: SessionManager) async {
        do {
            let registerStuff = try await self.registerUser(authProvider: authProvider, token: token)
            try await sessionManager.register(registerStuff: registerStuff)
        } catch {
            guard !Task.isCancelled else { return }
            print("[RegistrationView] Ha ocurrido un error: \(error)")
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Ha ocurrido un error al registrar la compañía.",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
}
struct RegistrationFields {
    var companyName: String = ""
    var companyNameEdited: Bool = false
    var companyNameError: String {
        if self.companyName == "" && self.companyNameEdited {
            return "El nombre de la empresa no puede estar vacio"
        } else {
            return ""
        }
    }
    var companyRUC: String = ""
    var companyRUCEdited: Bool = false
    var companyRUCError: String {
        if self.companyRUC == "" && self.companyRUCEdited {
            return "RUC"
        } else {
            return ""
        }
    }
    
    var errorRegistration: String = ""
}
