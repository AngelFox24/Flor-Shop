import SwiftUI
import FlorShopDTOs

struct RegistrationView: View {
    let provider: AuthProvider
    let token: String
    @Binding var path: [SessionRoutes]
    @Environment(SessionManager.self) var sessionManager
    @Environment(OverlayViewModel.self) var overlayViewModel
    var body: some View {
        ViewModelView { viewModel, binding in
            RegistrationFieldsView(viewModel: binding)
                .background(Color.background)
                .navigationTitle("Registrar compañía")
                .navigationBarTitleDisplayMode(.inline)
                .disabled(viewModel.isLoading)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await registerUser(viewModel: viewModel)
                }
        } factory: {
            RegistrationViewModelFactory.getViewModel()
        }
    }
    func registerUser(viewModel: RegistrationViewModel) async {
        let loadingId = self.overlayViewModel.showLoading(origin: "[RegistrationView]")
        do {
            let registerStuff = try await viewModel.registerUser(authProvider: self.provider, token: self.token)
            try await self.sessionManager.register(registerStuff: registerStuff)
            self.overlayViewModel.endLoading(id: loadingId, origin: "[RegistrationView]")
        } catch {
            print("[RegistrationView] Ha ocurrido un error: \(error)")
            self.overlayViewModel.showAlert(
                title: "Error",
                message: "Ha ocurrido un error al registrar la compañía.",
                primary: ConfirmAction(
                    title: "Aceptar",
                    action: {
                        self.overlayViewModel.endLoading(id: loadingId, origin: "[RegistrationView]")
                    }
                )
            )
        }
    }
}

struct RegistrationFieldsView: View {
    @Binding var viewModel: RegistrationViewModel
    var body: some View {
        ScrollView {
            VStack(spacing: 40){
                HStack {
                    VStack {
                        CustomTextField(title: "Nombre de la Tienda", value: $viewModel.registrationFields.companyName, edited: $viewModel.registrationFields.companyNameEdited)
                        if viewModel.registrationFields.companyNameError != "" {
                            ErrorMessageText(message: viewModel.registrationFields.companyNameError)
                            //.padding(.top, 18)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 10)
    }
}

//#Preview {
//    RegistrationView()
//}
