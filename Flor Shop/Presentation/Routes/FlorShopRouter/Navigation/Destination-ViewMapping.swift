import SwiftUI

@MainActor
@ViewBuilder
func view(for destination: PushDestination) -> some View {
    switch destination {
    case .selectCustomer:
        WithSession { ses in
            CustomerSelectionView(ses: ses)
        }
    case .editCustomer(let customerCic):
        WithSession { ses in
            AddCustomerView(ses: ses, customerCic: customerCic)
        }
    case .addCustomer:
        WithSession { ses in
            AddCustomerView(ses: ses)
        }
    case .customerHistory(let customerCic):
        WithSession { ses in
            CustomerHistoryView(ses: ses, customerCic: customerCic)
        }
    case .payment:
        WithSession { ses in
            PaymentView(ses: ses)
        }
    case .cartList:
        WithSession { ses in
            CartView(ses: ses)
        }
    case .editProduct(let productCic):
        WithSession { ses in
            AddProductView(ses: ses, productCic: productCic)
        }
    case .addProduct:
        WithSession { ses in
            AddProductView(ses: ses)
        }
    case .inviteEmployee:
        WithSession { ses in
            InviteEmployeeView(ses: ses)
        }
    case .payCustomerTotalDebd(let customerCic):
        WithSession { ses in
            PaymentCustomerView(customerCic: customerCic, ses: ses)
        }
    case .editEmployee(let employeeCic):
        WithSession { ses in
            EditEmployeeProfileView(employeeCic: employeeCic, ses: ses)
        }
    case .editRole(let roleCic):
        WithSession { ses in
            EditRoleView(roleCic: roleCic, ses: ses)
        }
    }
}

@ViewBuilder
func view(for destination: SheetDestination) -> some View {
//    Text("Not implemented")
    Group {
        switch destination {
        case .barcodeScanner(let action):
            BarcodeScannerView { code in
                action.action(code)
            }
            .presentationDetents([.fraction(0.3)])
//        case let .movieDescription(id):
//            MovieDescriptionScreen(movieID: id)
//
//        case let .movieDescriptionValue(id, title, description):
//            MovieDescriptionScreen(movieID: id, title: title, description: description)
        }
    }
//    .navigationBarTitleDisplayMode(.inline)
//    .addDismissButton()
//    .presentationDetents([.medium, .large])
//    .presentationBackground(.regularMaterial)
}

@ViewBuilder
func view(for destination: FullScreenDestination) -> some View {
    Text("Not implemented")
//    Group {
//        switch destination {
//        case let .movieGallery(id):
//            MovieImageGalleryScreen(movieID: id)
//
//        case let .movieGalleryValue(id, images, selectedImageIndex):
//            MovieImageGalleryScreen(movieID: id, images: images, selectedImage: selectedImageIndex)
//        case .completeEmployeeProfile:
//            WithSession { ses in
//                CompleteEmployeeProfileView(ses: ses)
//            }
//        }
//    }
//    .addDismissButton()
//    .presentationBackground(.black)
}
