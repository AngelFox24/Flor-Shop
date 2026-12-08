import SwiftUI
import FlorShopDTOs

struct RoleView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    @State private var viewModel: RoleViewModel
    let showMenu: () -> Void
    init(ses: SessionContainer, showMenu: @escaping () -> Void) {
        self.viewModel = RoleViewModelFactory.getViewModel(sessionContainer: ses)
        self.showMenu = showMenu
    }
    var body: some View {
        RoleListView(viewModel: $viewModel)
            .navigationTitle("Roles")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.background)
            .disabled(viewModel.isLoading)
            .alert(alert: $viewModel.alert, alertInfo: viewModel.alertInfo)
            .toolbar {
                LogoToolBar(action: showMenu)
                RoleBottomToolbar(destination: .editRole(roleCic: nil))
            }
            .task {
                await self.viewModel.loadInitialData()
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
