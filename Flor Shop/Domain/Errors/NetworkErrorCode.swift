import Foundation
import FlorShopDTOs

nonisolated enum NetworkErrorCode: Int, AppErrorCode {
    case connectionFailed = 1
    case timeout = 2
    case badURL = 3
    case invalidResponse = 4

    static let category: ErrorCategory = .network

    var action: AppErrorAction { .none }

    var descriptor: ErrorDescriptor {
        switch self {
        case .connectionFailed:
            return .init(
                title: "Problema de conexión",
                userMessage: "No pudimos comunicarnos con el servicio. Revisa tu conexión e inténtalo más tarde.",
                display: .alert,
                showsCode: true
            )
        case .timeout:
            return .init(
                title: "Tiempo de espera",
                userMessage: "El servicio tardó demasiado en responder. Inténtalo más tarde.",
                display: .alert,
                showsCode: true
            )
        case .badURL:
            return .init(
                title: "Solicitud inválida",
                userMessage: "No se pudo preparar la solicitud al servicio.",
                display: .alert,
                showsCode: true
            )
        case .invalidResponse:
            return .init(
                title: "Respuesta inválida",
                userMessage: "El servicio devolvió una respuesta no válida.",
                display: .alert,
                showsCode: true
            )
        }
    }
}
