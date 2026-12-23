import SwiftUI

struct PaymentCustomerView: View {
    @Environment(FlorShopRouter.self) private var router
    let customerCic: String
    let ses: SessionContainer
    var body: some View {
        ViewModelView { viewModel, binding in
            PaymentsCustomerFields(paymentViewModel: binding)
                .padding(.horizontal, 10)
                .background(Color.background)
                .disabled(viewModel.isLoading)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    MainConfirmationAsyncToolbar(disabled: false, isLoading: viewModel.isLoading, action: viewModel.saveTransaccion)
                }
                .saveTransactionTask(viewModel) {
                    await viewModel.payCustomerTotalDebd(back: router.back)
                }
                .task {
                    await viewModel.updateUI(customerCic: customerCic)
                }
        } factory: {
            PaymentCustomerViewModelFactory.getPaymentViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
    PaymentCustomerView(customerCic: UUID().uuidString, ses: SessionContainer.preview)
        .environment(mainRouter)
}

struct PaymentsCustomerFields: View {
    @Binding var paymentViewModel: PaymentCustomerViewModel
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Text("S/.")
                        .font(.custom("Artifika-Regular", size: 26))
                        .foregroundColor(.black)
                    Text("\(paymentViewModel.customer?.totalDebt.solesString, default: "0")")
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
                VStack {
                    if let customer = paymentViewModel.customer {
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
                    } else {
                        CardViewPlaceHolder1(size: 80)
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
