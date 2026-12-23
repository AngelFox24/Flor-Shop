import SwiftUI
import FlorShopDTOs

struct RoleView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    let ses: SessionContainer
    let showMenu: () -> Void
    var body: some View {
        ViewModelView { viewModel, binding in
            RoleListView(viewModel: binding)
                .navigationTitle("Roles")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    LogoToolBar(action: showMenu)
                    RoleBottomToolbar(destination: .editRole(roleCic: nil))
                }
                .task {
                    await viewModel.loadInitialData()
                }
        } factory: {
            RoleViewModelFactory.getViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    RoleView(ses: SessionContainer.preview, showMenu: {})
        .environment(mainRouter)
}

struct RoleListView: View {
    @Binding var viewModel: RoleViewModel
    var sizeCampo: CGFloat = 150
    var body: some View {
        ScrollView {
            ForEach(viewModel.availableRoles) { role in
                NavigationButton(destination: .push(.editRole(roleCic: role.roleCic))) {
                    RoleCardView(mainText: role.name)
                }
                .padding(.horizontal, 10)
            }
        }
        .scrollIndicators(ScrollIndicatorVisibility.hidden)
    }
}
