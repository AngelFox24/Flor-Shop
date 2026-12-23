import SwiftUI
import FlorShopDTOs
import AVFoundation

enum SessionRoutes: Hashable {
    case companySelection(provider: AuthProvider, token: String)
    case subsidiarySelection(companyCic: String)
    case registrationCompany(provider: AuthProvider, token: String)
}

struct WelcomeView: View {
    @Environment(SessionViewModel.self) var sessionViewModel
    @State private var path: [SessionRoutes] = []
    init() {
        print("[WelcomeView] Init")
//        self._viewModel = State(initialValue: VersionCheckViewModelFactory.getViewModel())
    }
    var body: some View {
        let _ = Self._printChanges()
        NavigationStack(path: $path) {
            ZStack {
                Color.primary
                    .ignoresSafeArea()
                VStack {
                    HStack {
                        Spacer()
                        Text("Iniciar Sesión")
                            .font(.custom("Artifika-Regular", size: 25))
                        Spacer()
                    }
                    .padding(.horizontal, 15)
                    ScrollView {
                        VStack(spacing: 30) {
                            Image("logo")
                                .resizable()
                                .scaledToFit()
                                .background(Color.launchBackground)
                                .cornerRadius(30)
                                .frame(width: 200, height: 200)
                            VStack(spacing: 20) {
                                Text("Hola! Bienvenido a Flor Shop")
                                    .font(.custom("Artifika-Regular", size: 30))
                                Text("Administra tu negocio fácilmente, Flor Shop te ayudará a gestionar tus recursos y ventas.")
                                    .font(.custom("Artifika-Regular", size: 20))
                                    .padding(.horizontal, 15)
                            }
                            VStack(spacing: 30) {
                                GoogleSingInButton { token in
                                    self.path.append(.companySelection(provider: .google, token: token))
                                }
                            }
                            .padding(.top, 30)
                            Spacer()
                        }
                        .padding(.top, 30)
                    }
                    .padding(.top, 1)//Resuelve el problema del desvanecimiento en el navigation back button
                }
            }
            .navigationDestination(for: SessionRoutes.self) { route in
                switch route {
                case .companySelection(let provider, let token):
                    let _ = print("[WelcomeView] companySelection path: \(path)")
                    CompanySelectionView(provider: provider, token: token, path: $path)
                case .subsidiarySelection(let companyCic):
                    let _ = print("[WelcomeView] subsidiarySelection path: \(path)")
                    SubsidiarySelectionView(companyCic: companyCic, path: $path)
                case .registrationCompany(let provider, let token):
                    RegistrationView(provider: provider, token: token, path: $path)
                }
            }
        }
        .task {
            await self.sessionViewModel.restoreSession()
        }
    }
}

#Preview {
    @Previewable @State var sessionViewModel = SessionViewModelFactory.getSessionViewModel(sessionRepository: SessionRepositoryImpl.mock())
    WelcomeView()
        .environment(sessionViewModel)
}
