import SwiftUI
import FlorShopDTOs

struct InvitationView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(FlorShopRouter.self) var florShopRouter
    let ses: SessionContainer
    let showMenu: () -> Void
    var body: some View {
        ViewModelView { viewModel, binding in
            InvitationListView(viewModel: binding)
                .navigationTitle("Invitaciones")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    LogoToolBar(action: showMenu)
                    RoleBottomToolbar(destination: .inviteEmployee)
                }
                .task {
                    await viewModel.loadInitialData()
                }
        } factory: {
            InvitationViewModelFactory.getViewModel(sessionContainer: ses)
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
