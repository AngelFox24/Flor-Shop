import SwiftUI
import FlorShopDTOs

struct InvitationView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    @State private var viewModel: InvitationViewModel
    let showMenu: () -> Void
    init(ses: SessionContainer, showMenu: @escaping () -> Void) {
        self.viewModel = InvitationViewModelFactory.getViewModel(sessionContainer: ses)
        self.showMenu = showMenu
    }
    var body: some View {
        InvitationListView(viewModel: $viewModel)
            .navigationTitle("Invitaciones")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.background)
            .disabled(viewModel.isLoading)
            .alert(alert: $viewModel.alert, alertInfo: viewModel.alertInfo)
            .toolbar {
                LogoToolBar(action: showMenu)
                RoleBottomToolbar(destination: .inviteEmployee)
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

struct InvitationListView: View {
    @Binding var viewModel: InvitationViewModel
    var sizeCampo: CGFloat = 150
    var body: some View {
        VStack(spacing: 0) {
            if viewModel.invitations.count == 0 {
                VStack {
                    Image("groundhog_finding")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 300, height: 300)
                    Text("No hay invitaciones aún.")
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                        .font(.custom("Artifika-Regular", size: 18))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.invitations) { invitation in
                        CardViewTipe5(
                            topStatus: "Invitado por: \(invitation.invitedByEmployeeName + " " + (invitation.invitedByEmployeeLastName))",
                            mainText: invitation.email,
                            secondaryText: invitation.roleName,
                            size: 80
                        )
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.background)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.revokeInvitations(invitationCic: invitation.invitationCic)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .tint(Color.accentColor)
                        }
                    }
                }
                .scrollIndicators(ScrollIndicatorVisibility.hidden)
                .listStyle(PlainListStyle())
            }
        }
        .padding(.horizontal, 10)
    }
}
