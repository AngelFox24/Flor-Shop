import Foundation

nonisolated enum BusinessErrorCode: Int, AppErrorCode {
    case outOfStock = 2
    case duplicateProductName = 3
    case duplicateBarCode = 4
    case customerDebtHasChange = 5

    static let category: ErrorCategory = .business

    var descriptor: ErrorDescriptor {
        switch self {
        case .outOfStock:
            return .init(
                userMessage: "No hay stock suficiente para completar la operación.",
                display: .alert,
                showsCode: true
            )
        case .duplicateProductName:
            return .init(
                userMessage: "Ya existe un producto con ese nombre.",
                display: .alert,
                showsCode: true
            )
        case .duplicateBarCode:
            return .init(
                userMessage: "Ya existe un producto con ese código de barras.",
                display: .alert,
                showsCode: true
            )
        case .customerDebtHasChange:
            return .init(
                userMessage: "Quedó un vuelto pendiente para el cliente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}

extension AppError {
    static func be(
        _ code: BusinessErrorCode,
        debugDetail: String? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        AppError(
            category: .business,
            code: code.rawValue,
            descriptor: code.descriptor,
            debugDetail: debugDetail,
            underlyingCode: underlyingCode
        )
    }
}
