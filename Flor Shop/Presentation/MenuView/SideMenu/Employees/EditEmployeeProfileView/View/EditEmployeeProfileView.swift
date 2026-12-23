import SwiftUI
import FlorShopDTOs

struct EditEmployeeProfileView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    let employeeCic: String
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            EditEmployeeProfileListView(viewModel: binding)
                .navigationTitle("Complete su perfil")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.saveEmployeeProfile(dismiss: dismiss)
                }
                .task {
                    await viewModel.loadEmployeeProfile(employeeCic: employeeCic, dismiss: dismiss)
                }
        } factory: {
            EditEmployeeProfileViewModelFactory.getViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var overlayModel = OverlayViewModel()
    EditEmployeeProfileView(employeeCic: UUID().uuidString, ses: SessionContainer.preview)
        .environment(overlayModel)
}

struct EditEmployeeProfileListView: View {
    @Binding var viewModel: EditEmployeeProfileViewModel
    var sizeCampo: CGFloat = 150
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            CustomImageView(
                uiImage: $viewModel.selectedLocalImage,
                size: sizeCampo,
                searchFromInternet: nil,
                searchFromGallery: searchFromGallery,
                takePhoto: takePhoto
            )
            .photosPicker(isPresented: $viewModel.fields.isShowingPicker, selection: $viewModel.selectionImage, matching: .any(of: [.images, .screenshots]))
            .disabled(viewModel.fields.isPickerDisable)
            //TODO: Cambiar CustomTextField por otro que solo muestre texto sin editar solo para los que definitivamente no se editaran
            CustomTextField(title: "Nombre" , value: $viewModel.fields.name, edited: .constant(false), disable: viewModel.fields.isNameDisable)
            CustomTextField(title: "Apellidos" , value: $viewModel.fields.lastName, edited: .constant(false), disable: viewModel.fields.isLastNameDisable)
            CustomTextField(title: "Correo" , value: $viewModel.fields.email, edited: .constant(false), disable: viewModel.fields.isEmailDisable)
            CustomTextField(title: "Móvil" , value: $viewModel.fields.phone, edited: .constant(false), disable: viewModel.fields.isPhoneDisable)
            DropDownView(hind: "Role", options: viewModel.availableRoles, anchor: .bottom, selection: $viewModel.currentRole)
        }
        .padding(.horizontal, 10)
    }
    private func searchFromGallery() {
        viewModel.fields.isShowingPicker = true
    }
    private func takePhoto() {
        
    }
}
