import Foundation
import FlorShopDTOs

nonisolated enum BusinessErrorCode: Int, AppErrorCode {
    case invalidRequest = 1
    case outOfStock = 2
    case customerChangePending = 3

    static let category: ErrorCategory = .business

    var action: AppErrorAction { .none }

    var descriptor: ErrorDescriptor {
        switch self {
        case .invalidRequest:
            return .init(
                title: "Solicitud inválida",
                userMessage: "Los datos enviados no son válidos. Revisa la información e inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .outOfStock:
            return .init(
                title: "Sin stock",
                userMessage: "No hay stock suficiente para completar la operación.",
                display: .alert,
                showsCode: true
            )
        case .customerChangePending:
            return .init(
                title: "Vuelto pendiente",
                userMessage: "Quedó un vuelto pendiente para el cliente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}
