import SwiftUI
import FlorShopDTOs

struct InviteEmployeeView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) private var router
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            InviteEmployeeListController(viewModel: binding)
                .navigationTitle("Invitar empleado")
                .navigationBarTitleDisplayMode(.inline)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.inviteEmployee(back: router.back)
                }
                .task {
                    await viewModel.loadInitialData(dismiss: dismiss)
                }
        } factory: {
            InviteEmployeeViewModelFactory.getInviteEmployeeViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    InviteEmployeeView(ses: SessionContainer.preview)
        .environment(mainRouter)
}

struct InviteEmployeeListController: View {
    @Binding var viewModel: InviteEmployeeViewModel
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                CustomTextField(title: "Correo" , value: $viewModel.email, edited: .constant(false))
                DropDownView(hind: "Role", options: viewModel.availableRoles, anchor: .bottom, selection: $viewModel.currentRole)
            }
        }
        .padding(.horizontal, 10)
        .background(Color.background)
    }
}

nonisolated struct Local: Listable {
    let identifier: String = UUID().uuidString
    let name: String
}


