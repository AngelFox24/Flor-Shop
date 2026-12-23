import SwiftUI

struct SalesView: View {
    let ses: SessionContainer
    let showMenu: () -> Void
    var body: some View {
        ViewModelView { viewModel, binding in
            SalesListController(salesViewModel: binding)
                .navigationTitle("Ventas")
                .navigationSubtitle(viewModel.salesCurrentDateFilterString)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    LogoToolBar(action: showMenu)
                    SalesTopToolbar(salesViewModel: binding)
                    SalesBottomToolbar(salesViewModel: binding)
                }
                .task {
                    viewModel.updateUI()
                }
                .onChange(of: viewModel.order) { _, _ in
                    viewModel.updateUI()
                }
                .onChange(of: viewModel.grouper) { _, _ in
                    viewModel.updateUI()
                }
                .onChange(of: viewModel.salesCurrentDateFilter) { _, _ in
                    viewModel.updateUI()
                }
                .onChange(of: viewModel.salesDateInterval) { _, _ in
                    viewModel.updateUI()
                }
        } factory: {
            SalesViewModelFactory.getSalesViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    SalesView(ses: SessionContainer.preview, showMenu: {})
}

struct SalesListController: View {
    @Binding var salesViewModel: SalesViewModel
    var body: some View {
        VStack(spacing: 0) {
            if salesViewModel.salesDetailsList.count == 0 {
                VStack {
                    Image("groundhog_finding")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 300, height: 300)
                    Text("No hay ventas aún.")
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                        .font(.custom("Artifika-Regular", size: 18))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(salesViewModel.salesDetailsList) { saleDetail in
                        CardViewTipe2(
                            imageUrl: saleDetail.imageUrl,
                            mainText: saleDetail.productName,
                            mainIndicatorPrefix: "S/. ",
                            mainIndicator: saleDetail.subtotal.solesString,
                            mainIndicatorAlert: false,
                            secondaryIndicatorSuffix: " \(saleDetail.unitType.shortDescription)",
                            secondaryIndicator: saleDetail.quantityDisplay,
                            secondaryIndicatorAlert: false,
                            size: 80
                        )
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.background)
                        .onAppear {
                            if salesViewModel.shouldSalesDetailsListLoadData(saleDetail: saleDetail) {
                                loadSales()
                            }
                        }
                    }
                }
                .scrollIndicators(ScrollIndicatorVisibility.hidden)
                .listStyle(PlainListStyle())
                .safeAreaBar(edge: .top) {
                    SalesSafeAreaBar(
                        sales: salesViewModel.salesAmount.solesString,
                        cost: salesViewModel.costAmount.solesString,
                        revenue: salesViewModel.revenueAmount.solesString
                    )
                }
            }
        }
        .padding(.horizontal, 10)
        .background(Color.background)
    }
    private func loadSales() {
        Task {
            await salesViewModel.fetchSalesDetailsListNextPage()
        }
    }
}

