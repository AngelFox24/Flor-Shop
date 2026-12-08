import SwiftUI
import FlorShopDTOs

@MainActor
struct CompanySelectionView: View {
    @Environment(SessionManager.self) var sessionManager
    @Binding var path: [SessionRoutes]
    @State private var viewModel: CompanySelectionViewModel
    @State private var companies: [CompanyResponseDTO] = []
    let provider: AuthProvider
    let token: String
    init(provider: AuthProvider, token: String, path: Binding<[SessionRoutes]>) {
        self.viewModel = CompanySelectionViewModelFactory.getViewModel()
        self.provider = provider
        self.token = token
        self._path = path
    }
    var body: some View {
        CompanySelectionListView(path: $path, action: registerCompany, companies: companies)
            .navigationTitle("Seleccione la compañía")
            .navigationBarTitleDisplayMode(.inline)
            .alert(alert: $viewModel.alert, alertInfo: viewModel.alertInfo)
            .task {
                await self.loadInfo()
            }
    }
    private func registerCompany() {
        self.path.append(.registrationCompany(provider: self.provider, token: self.token))
    }
    private func loadInfo() async {
        do {
            let companies = try await self.sessionManager.login(provider: self.provider, token: self.token)
            self.companies = companies
        } catch {
            print("Error: \(error.localizedDescription)")
            viewModel.showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: error.localizedDescription,
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: {
                    viewModel.dismissAlert()
                })
            ))
        }
    }
}

#Preview {
    @Previewable @State var overlayViewModel = OverlayViewModel()
    @Previewable @State var sessionManager = SessionManager(sessionRepository: SessionRepositoryImpl.mock())
    CompanySelectionView(provider: .google, token: "", path: .constant([]))
        .environment(sessionManager)
        .environment(overlayViewModel)
}

struct CompanySelectionListView: View {
    @Binding var path: [SessionRoutes]
    let action: () -> Void
    let companies: [CompanyResponseDTO]
    var body: some View {
        HStack(spacing: 0) {
            if companies.isEmpty {
                HStack {
                    Spacer()
                    VStack {
                        Spacer()
                        Image("groundhog_finding")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 300, height: 300)
                        Text("No tienes ninguna empresa asociada.")
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                            .font(.custom("Artifika-Regular", size: 18))
                        Button(action: action) {
                            CustomButton1(text: "Registrar comnpañia")
                        }
                        Spacer()
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(companies) { companyDTO in
                            Button {
                                self.path.append(.subsidiarySelection(companyCic: companyDTO.company_cic))
                            } label: {
                                CardViewTipe1(
                                    imageUrl: nil,
                                    topStatusColor: companyDTO.is_company_owner ? Color.accentColor : .clear,
                                    topStatus: companyDTO.is_company_owner ? "Dueño" : "",
                                    mainText: companyDTO.name,
                                    secondaryText: "",
                                    size: 80
                                )
                                .contentShape(Rectangle()) // hace que todo el card sea clicable
                                .padding(.horizontal, 10)
                            }
                        }
                    }
                }
            }
        }
        .background(Color.background)
    }
}
