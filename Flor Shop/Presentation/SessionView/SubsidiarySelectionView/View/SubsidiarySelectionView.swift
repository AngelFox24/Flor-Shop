import SwiftUI
import Equatable
import FlorShopDTOs

@Equatable(isolation: .isolated)
struct SubsidiarySelectionView: View {
    let companyCic: String
    @Binding var path: [SessionRoutes]
    @Environment(SessionManager.self) var sessionManager
    var body: some View {
        let _ = Self._printChanges()
        ViewModelView { viewModel, binding in
            SubsidiarySelectionListView(viewModel: viewModel)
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
                    await viewModel.loadInfo(companyCic: companyCic, sessionManager: sessionManager)
                }
        } factory: {
            SubsidiarySelectionViewModelFactory.getViewModel()
        }
    }
}

#Preview {
    SubsidiarySelectionView(companyCic: UUID().uuidString, path: .constant([]))
}

struct SubsidiarySelectionListView: View {
    @Environment(SessionManager.self) var sessionManager
    var viewModel: SubsidiarySelectionViewModel
    var body: some View {
        let _ = Self._printChanges()
        HStack(spacing: 0) {
            if viewModel.subsidiaries.isEmpty {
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
                        ForEach(viewModel.subsidiaries) { subsidiaryDTO in
                            Button {
                                viewModel.selectSubsidiary(
                                    subsidiaryCic: subsidiaryDTO.subsidiary_cic,
                                    sessionManager: sessionManager
                                )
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
}
