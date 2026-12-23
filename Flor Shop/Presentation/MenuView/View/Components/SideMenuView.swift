import SwiftUI

struct SideMenuView: View {
    @Environment(SessionViewModel.self) var sessionViewModel
    @Environment(SessionContainer.self) var sessionContainer
    @Binding var menuTab: TabDestination
    let showMenu: () -> Void
    let navTabsIter: [TabDestination] = TabDestination.navTabs()
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.accentColor
                    .ignoresSafeArea()
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 15, content: {
                        VStack(alignment: .leading, spacing: 15, content: {
                            Image("logo")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .background(Color.launchBackground)
                                .frame(width: 80, height: 80)
                                .cornerRadius(15)
                                .padding(.top, 50)
                            VStack(alignment: .leading, spacing: 6, content: {
                                Text("Flor Shop")
                                    .font(.custom("Artifika-Regular", size: 30))
                                    .foregroundColor(Color(.white))
                                /*
                                Text("View Profile")
                                    .font(.custom("Artifika-Regular", size: 15))
                                    .foregroundColor(Color(.white))
                                    .opacity(0.7)
                                 */
                            })
                        })
                        .padding(.leading, 15)
                        VStack(alignment: .leading, spacing: 15, content: {
                            ForEach(navTabsIter, id: \.self) {tab in
                                TabButton(tab: tab, selectedTab: $menuTab, showMenu: {
                                    showMenu()
                                }, width: proxy.size.width)
                            }
                        })
                        Spacer()
                        VStack(alignment: .leading, spacing: 5, content: {
                            Button {
                                self.logout()
                            } label: {
                                LogoutButtonView(width: proxy.size.width)
                            }
                            Text("App Version 2.0.2")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .opacity(0.6)
                                .padding(.leading, 15)
                                .padding(.bottom, 10)
                        })
                    })
                    Spacer()
                }
            }
        }
    }
    private func logout() {
        Task {
            await self.sessionViewModel.logout()
            try? await self.sessionContainer.powerSyncService.disconnect()
        }
        
    }
}

extension TabDestination {
    var description: String {
        switch self {
        case .pointOfSale:
            return "Punto de Venta"
        case .sales:
            return "Ventas"
        case .customers:
            return "Clientes"
        case .employees:
            return "Empleados"
        case .roles:
            return "Roles"
        case .invitations:
            return "Invitaciones"
        case .settings:
            return "Ajustes"
        }
    }
    var icon: String {
        switch self {
        case .pointOfSale:
            return "house"
        case .sales:
            return "dollarsign.circle"
        case .customers:
            return "person.2"
        case .employees:
            return "person.text.rectangle"
        case .roles:
            return "person.text.rectangle"
        case .invitations:
            return "person.text.rectangle"
        case .settings:
            return "gearshape"
        }
    }
    var iconFill: String {
        switch self {
        case .pointOfSale:
            return "house.fill"
        case .sales:
            return "dollarsign.circle.fill"
        case .customers:
            return "person.2.fill"
        case .employees:
            return "person.text.rectangle.fill"
        case .roles:
            return "person.text.rectangle.fill"
        case .invitations:
            return "person.text.rectangle.fill"
        case .settings:
            return "gearshape.fill"
        }
    }
    static func navTabs() -> [TabDestination] {
        //return [.pointOfSaleTab, .salesTab, .customersTab, .employeesTab, .settingsTab]
        return [.pointOfSale, employees, .sales, .customers, .roles, .invitations]
    }
}

#Preview {
    SideMenuView(menuTab: .constant(.pointOfSale), showMenu: {})
}
