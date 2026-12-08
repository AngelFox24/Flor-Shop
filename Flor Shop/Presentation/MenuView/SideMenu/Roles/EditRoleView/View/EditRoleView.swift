import SwiftUI
import FlorShopDTOs

@MainActor
struct EditRoleView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    @State private var viewModel: EditRoleViewModel
    let roleCic: String?
    var tittle: String = "Crear Rol"
    init(roleCic: String?, ses: SessionContainer) {
        self.viewModel = EditRoleViewModelFactory.getViewModel(sessionContainer: ses)
        self.roleCic = roleCic
        if let _ = roleCic {
            self.tittle = "Editar rol"
        }
    }
    var body: some View {
        EditRoleListView(viewModel: $viewModel)
            .navigationTitle(tittle)
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.background)
            .disabled(viewModel.isLoading)
            .alert(alert: $viewModel.alert, alertInfo: viewModel.alertInfo)
            .toolbar {
                MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
            }
            .saveTransactionTask(viewModel) {
                await viewModel.saveRole(dismiss: dismiss)
            }
            .task {
                await self.viewModel.loadInitialData(roleCic: roleCic)
            }
    }
}

#Preview {
    EditRoleView(roleCic: UUID().uuidString, ses: SessionContainer.preview)
}

struct EditRoleListView: View {
    @Binding var viewModel: EditRoleViewModel
    var sizeCampo: CGFloat = 150
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            CustomTextField(title: "Nombre" , value: $viewModel.roleName, edited: .constant(false), disable: viewModel.roleNameIsDisable)
            VStack {
                HStack {
                    HStack {
                        CustomTextField(title: "Estado" ,value: .constant(viewModel.isActive ? "Activo" : "Inactivo"), edited: .constant(false), disable: true)
                    }
                    Toggle("", isOn: $viewModel.isActive)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: Color.accentColor))
                        .padding(.horizontal, 5)
                        .disabled(viewModel.roleNameIsDisable)
                }
            }
            VStack {
                ForEach(viewModel.allPermissions) { permission in
                    Toggle(permission.name, isOn: Binding(
                        get: { viewModel.isSelected(permission) },
                        set: { _ in viewModel.toggle(permission) }
                    ))
                    .toggleStyle(SwitchToggleStyle(tint: Color.accentColor))
                    .padding(.horizontal, 5)
                    .disabled(viewModel.roleNameIsDisable)
                }
            }
            .padding(.top, 10)
        }
        .padding(.horizontal, 10)
    }
}
