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
        descriptor(for: .api)
    }

    func descriptor(for service: NetworkService) -> ErrorDescriptor {
        switch (self, service) {
        case (.connectionFailed, .api):
            return .init(
                title: "Problema de conexión",
                userMessage: "No pudimos comunicarnos con el servicio. Revisa tu conexión e inténtalo más tarde.",
                display: .alert,
                showsCode: true
            )
        case (.timeout, .api):
            return .init(
                title: "Tiempo de espera",
                userMessage: "El servicio tardó demasiado en responder. Inténtalo más tarde.",
                display: .alert,
                showsCode: true
            )
        case (.badURL, .api):
            return .init(
                title: "Solicitud inválida",
                userMessage: "No se pudo preparar la solicitud al servicio.",
                display: .alert,
                showsCode: true
            )
        case (.invalidResponse, .api):
            return .init(
                title: "Respuesta inválida",
                userMessage: "El servicio devolvió una respuesta no válida.",
                display: .alert,
                showsCode: true
            )
        case (.connectionFailed, .sync):
            return .init(
                title: "Problema de sincronización",
                userMessage: "La sincronización ha fallado. No pudimos comunicarnos con el servicio de sincronización; espera mientras se reintenta automáticamente.",
                display: .alert,
                showsCode: true
            )
        case (.timeout, .sync):
            return .init(
                title: "Problema de sincronización",
                userMessage: "La sincronización ha fallado. El servicio de sincronización tardó demasiado en responder; espera mientras se reintenta automáticamente.",
                display: .alert,
                showsCode: true
            )
        case (.badURL, .sync), (.invalidResponse, .sync):
            return .init(
                title: "Problema de sincronización",
                userMessage: "La sincronización ha fallado. Espera mientras se reintenta automáticamente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}
