import SwiftUI
import FlorShopDTOs

@MainActor
struct EditRoleView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    let roleCic: String?
    let ses: SessionContainer
    var tittle: String { roleCic == nil ? "Crear Rol" : "Editar rol" }
    var body: some View {
        ViewModelView { viewModel, binding in
            EditRoleListView(viewModel: binding)
                .navigationTitle(tittle)
                .navigationBarTitleDisplayMode(.inline)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.saveRole(dismiss: dismiss)
                }
                .task {
                    await viewModel.loadInitialData(roleCic: roleCic)
                }
        } factory: {
            EditRoleViewModelFactory.getViewModel(sessionContainer: ses)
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
