import SwiftUI
import FlorShopDTOs

struct CartView: View {
    @Environment(FlorShopRouter.self) private var router
    @Environment(OverlayViewModel.self) private var overlayViewModel
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            ListCartController(cartViewModel: binding, backAction: router.back)
                .navigationTitle("Carrito")
                .navigationSubtitle(Text("\(viewModel.customerInCar?.name, default: "Cliente desconocido")"))
                .navigationBarTitleDisplayMode(.inline)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    CartTopToolbar(
                        cartViewModel: binding,
                        scannerAction: { barcode in
                            viewModel.addProductInCart(barcode: barcode, overlayViewModel: overlayViewModel)
                        }
                    )
                }
                .task {
                    await viewModel.fetchCart()
                }
        } factory: {
            CartViewModelFactory.getCartViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    @Previewable @State var overlayViewModel = OverlayViewModel()
    CartView(ses: SessionContainer.preview)
        .environment(mainRouter)
        .environment(overlayViewModel)
}

struct ListCartController: View {
    @Environment(OverlayViewModel.self) private var overlayViewModel
    @Binding var cartViewModel: CartViewModel
    let backAction: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            if let cart = cartViewModel.cartCoreData {
                List {
                    ForEach(cart.cartDetails) { cartDetail in
                        Button {
                            cartViewModel.showEditAmountView(
                                cartDetailId: cartDetail.id,
                                productName: cartDetail.product.name,
                                imageUrl: cartDetail.product.imageUrl,
                                unitType: cartDetail.product.unitType,
                                initialAmount: cartDetail.quantity,
                                overlayViewModel: overlayViewModel
                            )
                        } label: {
                            CartCardView(
                                cartDetailId: cartDetail.id,
                                imageUrl: cartDetail.product.imageUrl,
                                productName: cartDetail.product.name,
                                mainIndicatorPrefix: "S/. ",
                                mainIndicator: cartDetail.product.unitPrice.solesString,
                                secondaryIndicatorSuffix: " \(cartDetail.product.unitType.shortDescription)",
                                secondaryIndicator: cartDetail.quantityDisplay,
                                decreceProductAmount: { cartDetailId in
                                    cartViewModel.decreceProductAmount(cartDetailId: cartDetailId)
                                },
                                increaceProductAmount: { cartDetailId in
                                    cartViewModel.increaceProductAmount(cartDetailId: cartDetailId)
                                }
                            )
                        }
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.background)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive, action: {
                                cartViewModel.deleteCartDetailAndRefresh(cartDetailId: cartDetail.id)
                            }, label: {
                                Image(systemName: "trash")
                            })
                            .tint(Color.accentColor)
                        }
                    }
                    .listRowSeparator(.hidden)
                }
                .scrollIndicators(ScrollIndicatorVisibility.hidden)
                .listStyle(PlainListStyle())
                .safeAreaBar(edge: .top, alignment: .center) {
                    let total = cartViewModel.cartCoreData?.total.solesString ?? "0"
//                    let _ = print("[ListCartController] total: \(total)")
                    TotalSafeAreaBarView(total: total)
                }
            } else {
                HStack {
                    Spacer()
                    VStack {
                        Spacer()
                        Image("groundhog-money")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 300, height: 300)
                        Text("Deslizemos productos al carrito de ventas.")
                            .font(.custom("Artifika-Regular", size: 18))
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                        Button(action: backAction) {
                            CustomButton1(text: "Ir a Productos")
                        }
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 10)
        .background(Color.background)
    }
}
