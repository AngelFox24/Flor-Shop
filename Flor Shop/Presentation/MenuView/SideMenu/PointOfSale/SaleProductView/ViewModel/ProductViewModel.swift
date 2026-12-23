import Foundation
import SwiftUI

@Observable
final class ProductViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var productsCoreData: [Product] = []
    var searchText: String = ""
    var primaryOrder: PrimaryOrder = .nameAsc
    var filterAttribute: ProductsFilterAttributes = .allProducts
    var cartCount: Int = 0
    //Task management
    var taskID: String { "\(self.searchText)-\(self.primaryOrder)-\(self.filterAttribute)" }
    
    private let getProductsUseCase: any GetProductsUseCase
    private let addProductoToCartUseCase: any AddProductoToCartUseCase
    
    init(
        getProductsUseCase: any GetProductsUseCase,
        addProductoToCartUseCase: any AddProductoToCartUseCase
    ) {
        self.getProductsUseCase = getProductsUseCase
        self.addProductoToCartUseCase = addProductoToCartUseCase
    }
    func updateCartQuantity() async {
        do {
            let quatity = try await self.addProductoToCartUseCase.getCartQuantity()
            self.cartCount = quatity
            print("[ProductViewModel] Cart quantity: \(self.cartCount, default: "nil")")
        } catch {
            self.cartCount = 0
        }
    }
    func addProductoToCarrito(productCic: String) async throws {
        try await self.addProductoToCartUseCase.execute(productCic: productCic)
    }
    func watchProducts() async throws {
        for try await products in try self.getProductsUseCase
            .watchProducts(seachText: searchText, primaryOrder: primaryOrder, filterAttribute: filterAttribute) {
            try Task.checkCancellation()
            withAnimation {
                self.productsCoreData = products
            }
        }
    }
    func watchProductsHandlingErrors() async {
        do {
            print("[SaleProductView] watchProducts")
            try await watchProducts()
        } catch {
            guard !Task.isCancelled else { return }
            showAlert(alertInfo: AlertInfo(
                tittle: "Error",
                message: "Ha ocurrido un error al cargar los productos.",
                mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self] in
                    self?.dismissAlert()
                })
            ))
        }
    }
    func agregarProductoACarrito(productCic: String, overlayViewModel: OverlayViewModel) {
        let loadingId = overlayViewModel.showLoading(origin: "[SaleListProductView]")
        Task {
            do {
                try await self.addProductoToCarrito(productCic: productCic)
                await self.updateCartQuantity()
                overlayViewModel.endLoading(id: loadingId, origin: "[SaleListProductView]")
            } catch {
                overlayViewModel.endLoading(id: loadingId, origin: "[SaleListProductView]")
                guard !Task.isCancelled else { return }
                print("[SaleListProductView] Ha ocurrido un error: \(error)")
                self.showAlert(alertInfo: AlertInfo(
                    tittle: "Error",
                    message: "Ha ocurrido un error al agregar producto al carrito.",
                    mainButton: AlertInfo.ButtonConfig(text: "Aceptar", action: { [weak self = self] in
                        self?.dismissAlert()
                    })
                ))
            }
        }
    }
}
