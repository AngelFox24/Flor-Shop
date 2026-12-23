import SwiftUI

struct PaymentView: View {
    @Environment(FlorShopRouter.self) private var router
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            PaymentsFields(paymentViewModel: binding)
                .padding(.horizontal, 10)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: viewModel.disabled, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.registerSale()
                }
                .task {
                    await viewModel.fetchCart()
                }
        } factory: {
            PaymentViewModelFactory.getPaymentViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var overlayViewModel = OverlayViewModel()
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    PaymentView(ses: SessionContainer.preview)
        .environment(mainRouter)
        .environment(overlayViewModel)
}

struct PaymentsFields: View {
    @Binding var paymentViewModel: PaymentViewModel
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Text("S/.")
                        .font(.custom("Artifika-Regular", size: 26))
                        .foregroundColor(.black)
                    Text(paymentViewModel.totalDisplay)
                        .font(.custom("Artifika-Regular", size: 55))
                        .foregroundColor(.black)
                }
                .padding(.vertical, 20)
                HStack {
                    Text("Cobrar a:")
                        .font(.custom("Artifika-Regular", size: 20))
                        .foregroundColor(.black)
                    Spacer()
                }
                NavigationButton(push: .selectCustomer) {
                    VStack {
                        if let customer = paymentViewModel.customerInCar {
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
                            .contextMenu {
                                Button(role: .destructive) {
                                    paymentViewModel.unlinkClient()
                                } label: {
                                    Text("Desvincular Cliente")
                                }
                            }
                        } else {
                            CardViewPlaceHolder1(size: 80)
                        }
                    }
                }
                HStack {
                    Spacer()
                    ForEach(paymentViewModel.paymentTypes, id: \.self) { paymentType in
                        Button {
                            paymentViewModel.paymentType = paymentType
                        } label: {
                            CardViewTipe4(icon: paymentType.icon, text: paymentType.description, enable: paymentViewModel.paymentType == paymentType)
                        }
                        Spacer()
                    }
                }
            }
        }
    }
}
