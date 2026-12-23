import SwiftUI
import Equatable
import FlorShopDTOs

@Equatable(isolation: .isolated)
struct SubsidiarySelectionView: View {
    let companyCic: String
    @Binding var path: [SessionRoutes]
    @Environment(SessionManager.self) var sessionManager
    @State var subsidiaries: [SubsidiaryResponseDTO] = []
    var body: some View {
        let _ = Self._printChanges()
        ViewModelView { viewModel, binding in
            SubsidiarySelectionListView(viewModel: viewModel, subsidiaries: subsidiaries)
                .background(Color.background)
                .navigationTitle("Seleccione la sucursal")
                .navigationBarTitleDisplayMode(.inline)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .task {
                    // TODO: Revisar invalidaciones/re-renderizados innecesarios.
                    // Cuando `selectSubsidiary` asigna `sessionContainer` dentro de SessionManager,
                    // MainView cambia de WelcomeView -> MainContentView.
                    // Sin embargo, antes de salir completamente de jerarquía,
                    // SubsidiarySelectionView vuelve a invalidarse/re-renderizarse y `.task`
                    // se ejecuta nuevamente, generando requests duplicados/cancelados
                    // (`URLError.cancelled` -999).
                    // Investigar por qué el cambio observable de `@Environment(SessionManager.self)`
                    // provoca una nueva reconciliación/montaje de esta vista en lugar de desmontarla directamente.
                    await loadInfo(viewModel: viewModel)
                }
        } factory: {
            SubsidiarySelectionViewModelFactory.getViewModel()
        }
    }
    private func loadInfo(viewModel: SubsidiarySelectionViewModel) async {
        do {
            let subsidiaries = try await self.sessionManager.getSubsidiaries(companyCic: self.companyCic)
            self.subsidiaries = subsidiaries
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
    SubsidiarySelectionView(companyCic: UUID().uuidString, path: .constant([]))
}

struct SubsidiarySelectionListView: View {
    @Environment(SessionManager.self) var sessionManager
    var viewModel: SubsidiarySelectionViewModel
    let subsidiaries: [SubsidiaryResponseDTO]
    var body: some View {
        let _ = Self._printChanges()
        HStack(spacing: 0) {
            if subsidiaries.isEmpty {
                HStack {
                    Spacer()
                    VStack {
                        Spacer()
                        Image("groundhog_finding")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 300, height: 300)
                        Text("Aún no tiene ninguna sucursal asociada.")
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                            .font(.custom("Artifika-Regular", size: 18))
                        Spacer()
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(subsidiaries) { subsidiaryDTO in
                            Button {
                                selectSubsidiary(subsidiaryCic: subsidiaryDTO.subsidiary_cic)
                            } label: {
                                CardViewTipe1(
                                    imageUrl: nil,
                                    topStatusColor: .clear,
                                    topStatus: "",
                                    mainText: subsidiaryDTO.name,
                                    secondaryText: "raro",
                                    size: 80
                                )
                                .padding(.horizontal, 10)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                                .listRowBackground(Color.background)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func selectSubsidiary(subsidiaryCic: String) {
        Task {
            do {
                try await self.sessionManager.selectSubsidiary(subsidiaryCic: subsidiaryCic)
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
}
