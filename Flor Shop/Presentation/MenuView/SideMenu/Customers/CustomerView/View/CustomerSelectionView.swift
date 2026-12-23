import SwiftUI

struct WithSession<Content: View>: View {
    @Environment(SessionContainer.self) private var ses
    let content: (SessionContainer) -> Content

    init(@ViewBuilder content: @escaping (SessionContainer) -> Content) {
        self.content = content
    }

    var body: some View {
        content(ses)
    }
}

struct CustomerSelectionView: View {
    @Environment(FlorShopRouter.self) private var router
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            CustomerSelectionListController(customerViewModel: binding, backAction: router.back)
                .navigationTitle("Clientes")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: binding.searchText, placement: .toolbar)
                .searchToolbarBehavior(.minimize)
                .toolbar {
                    CustomerTopToolbar(viewModel: binding)
                    MainBottomToolbar(destination: .addCustomer)
                }
                .task {
                    viewModel.updateUI()
                }
        } factory: {
            CustomerViewModelFactory.getCustomerViewModelFactory(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    CustomerSelectionView(ses: SessionContainer.preview)
        .environment(mainRouter)
}

struct CustomerSelectionListController: View {
    @Binding var customerViewModel: CustomerViewModel
    let backAction: () -> Void
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if customerViewModel.customerList.count == 0 {
                    CustomerEmptyView()
                } else {
                    List {
                        ForEach(customerViewModel.customerList) { customer in
                            CustomerCardView(
                                imageUrl: customer.imageUrl,
                                mainText: customer.mainText,
                                mainIndicatorPrefix: "S/. ",
                                mainIndicator: customer.totalDebt.solesString,
                                mainIndicatorAlert: customer.isCreditLimit,
                                secondaryIndicatorSuffix: customer.secondaryIndicatorSuffix,
                                secondaryIndicator: customer.secondaryIndicator,
                                secondaryIndicatorAlert: customer.isDateLimit
                            )
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                            .listRowBackground(Color.background)
                            .onTapGesture {
                                customerViewModel.setCustomerInCart(customer: customer)
                                backAction()
                            }
                        }
                    }
                    .scrollIndicators(ScrollIndicatorVisibility.hidden)
                    .listStyle(PlainListStyle())
                }
            }
            .padding(.horizontal, 10)
            .background(Color.background)
        }
    }
}
