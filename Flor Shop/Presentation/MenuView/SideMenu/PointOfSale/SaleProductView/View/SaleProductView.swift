import SwiftUI
import Equatable

@Equatable
struct SaleProductView: View {
    @Environment(SessionContainer.self) private var sessionContainer
    @EquatableIgnoredUnsafeClosure
    let showMenu: () -> Void
    var body: some View {
        ViewModelView { viewModel, binding in
            SaleListProductView(viewModel: viewModel)
                .navigationTitle("Productos")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: binding.searchText, placement: .toolbar)
                .searchToolbarBehavior(.minimize)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    LogoToolBar(action: showMenu)
                    ProductTopToolbar(productViewModel: binding)
                    MainBottomToolbar(destination: .addProduct)
                }
                .task(id: viewModel.taskID) {
                    await viewModel.watchProductsHandlingErrors()
                }
        } factory: {
            ProductViewModelFactory.getProductViewModel(sessionContainer: sessionContainer)
        }
    }
}
#Preview {
    @Previewable @State var overlay = OverlayViewModel()
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    let session = SessionContainer.preview
    SaleProductView(showMenu: {})
        .environment(mainRouter)
        .environment(session)
        .environment(overlay)
}

struct SaleListProductView: View {
    @Environment(OverlayViewModel.self) private var overlayViewModel
    var viewModel: ProductViewModel
    var body: some View {
        HStack(spacing: 0) {
            if viewModel.productsCoreData.count == 0 {
                EmptyView(
                    imageName: "groundhog_finding",
                    text: "Agreguemos productos a nuestra tienda.",
                    textButton: "Agregar",
                    pushDestination: .addProduct
                )
            } else {
                List {
                    ForEach(viewModel.productsCoreData) { producto in
                        ProductCardView(
                            imageUrl: producto.imageUrl,
                            mainText: producto.name,
                            mainIndicatorPrefix: "S/. ",
                            mainIndicator: producto.unitPrice.solesString,
                            secondaryIndicatorSuffix: " \(producto.unitType.shortDescription)",
                            secondaryIndicator: producto.quantityDisplay
                        )
                        .padding(.horizontal, 10)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.background)
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                guard let productCic = producto.productCic else { return }
                                viewModel.agregarProductoACarrito(
                                    productCic: productCic,
                                    overlayViewModel: overlayViewModel
                                )
                            } label: {
                                Image(systemName: "cart")
                            }
                            .tint(Color.accentColor)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            if let productCic = producto.productCic {
                                NavigationButton(push: .editProduct(productCic: productCic)) {
                                    Image(systemName: "pencil")
                                }
                                .tint(Color.accentColor)
                            } else {
                                Image(systemName: "pencil")
                                    .tint(Color.gray)
                            }
                        }
                    }
                }
                .scrollIndicators(ScrollIndicatorVisibility.hidden)
                .listStyle(PlainListStyle())
            }
        }
    }
}
