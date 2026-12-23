import SwiftUI
import FlorShopDTOs

struct InviteEmployeeView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) private var router
    @Environment(OverlayViewModel.self) private var overlayViewModel
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            InviteEmployeeListController(viewModel: binding)
                .navigationTitle("Invitar empleado")
                .navigationBarTitleDisplayMode(.inline)
                .disabled(viewModel.isLoading)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await inviteEmployee(viewModel: viewModel)
                }
                .task {
                    await viewModel.loadInitialData(dismiss: dismiss)
                }
        } factory: {
            InviteEmployeeViewModelFactory.getInviteEmployeeViewModel(sessionContainer: ses)
        }
    }
    
    private func inviteEmployee(viewModel: InviteEmployeeViewModel) async {
        let loadingId = self.overlayViewModel.showLoading(origin: "[AddEmployeeView]")
        do {
            try await viewModel.inviteEmployee()
            router.back()
            self.overlayViewModel.endLoading(id: loadingId, origin: "[AddEmployeeView]")
        } catch {
            print("Error al registrar invitacion de empleado: \(error.localizedDescription)")
            self.overlayViewModel.showAlert(
                title: "Error",
                message: "Error al registrar invitacion de empleado: \(error.localizedDescription)",
                primary: ConfirmAction(
                    title: "Aceptar",
                    action: {
                        self.overlayViewModel.endLoading(id: loadingId, origin: "[AddEmployeeView]")
                    }
                )
            )
        }
    }
}

#Preview {
    @Previewable @State var overlayViewModel = OverlayViewModel()
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    InviteEmployeeView(ses: SessionContainer.preview)
        .environment(mainRouter)
        .environment(overlayViewModel)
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

struct Local: Listable {
    let identifier: String = UUID().uuidString
    let name: String
}


