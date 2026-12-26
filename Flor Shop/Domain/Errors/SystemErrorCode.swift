import Foundation
import FlorShopDTOs

nonisolated enum SystemErrorCode: Int, AppErrorCode {
    case decodingFailed = 1
    case encodingFailed = 2
    case internalError = 3
    case keychainReadFailed = 4
    case keychainSaveFailed = 5
    case localStorageReadFailed = 6
    case localStorageWriteFailed = 7
    case imageProcessingFailed = 8
    case unknown = 999

    static let category: ErrorCategory = .system

    var action: AppErrorAction { .none }

    var descriptor: ErrorDescriptor {
        switch self {
        case .decodingFailed:
            return .init(
                title: "Algo salió mal",
                userMessage: "No se pudo interpretar la respuesta del servicio.",
                display: .alert,
                showsCode: true
            )
        case .encodingFailed:
            return .init(
                title: "Algo salió mal",
                userMessage: "No se pudo preparar la información para enviarla.",
                display: .alert,
                showsCode: true
            )
        case .internalError:
            return .init(
                title: "Algo salió mal",
                userMessage: "Ocurrió un error inesperado en la aplicación.",
                display: .alert,
                showsCode: true
            )
        case .keychainReadFailed:
            return .init(
                title: "Datos seguros",
                userMessage: "No pudimos acceder a los datos seguros del dispositivo. Intenta reiniciar la app.",
                display: .alert,
                showsCode: true
            )
        case .keychainSaveFailed:
            return .init(
                title: "Datos seguros",
                userMessage: "No pudimos guardar los datos seguros del dispositivo. Intenta reiniciar la app.",
                display: .alert,
                showsCode: true
            )
        case .localStorageReadFailed:
            return .init(
                title: "Datos locales",
                userMessage: "No pudimos leer la información local del dispositivo. Inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .localStorageWriteFailed:
            return .init(
                title: "Datos locales",
                userMessage: "No pudimos guardar la información en el dispositivo. Inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .imageProcessingFailed:
            return .init(
                title: "Imagen",
                userMessage: "No se pudo procesar la imagen. Inténtalo con otra imagen.",
                display: .alert,
                showsCode: true
            )
        case .unknown:
            return .init(
                title: "Algo salió mal",
                userMessage: "No pudimos completar la operación. Si el problema continúa, contacta a soporte indicando el código de referencia.",
                display: .alert,
                showsCode: true
            )
        }
    }
}
