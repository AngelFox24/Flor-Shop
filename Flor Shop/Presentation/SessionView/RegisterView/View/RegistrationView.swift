import SwiftUI
import FlorShopDTOs

struct RegistrationView: View {
    let provider: AuthProvider
    let token: String
    @Binding var path: [SessionRoutes]
    @Environment(SessionViewModel.self) var sessionViewModel
    var body: some View {
        ViewModelView { viewModel, binding in
            RegistrationFieldsView(viewModel: binding)
                .background(Color.background)
                .navigationTitle("Registrar compañía")
                .navigationBarTitleDisplayMode(.inline)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.registerUser(authProvider: provider, token: token, sessionViewModel: sessionViewModel)
                }
        } factory: {
            RegistrationViewModelFactory.getViewModel()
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
