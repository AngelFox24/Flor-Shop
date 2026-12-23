import Foundation

nonisolated enum NetworkErrorCode: Int, AppErrorCode {
    case connectionLost = 1
    case noInternet = 2
    case timeout = 3
    case serverUnreachable = 4

    static let category: ErrorCategory = .network

    var descriptor: ErrorDescriptor {
        switch self {
        case .connectionLost:
            return .init(
                userMessage: "Se perdió la conexión con el servidor. Inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .noInternet:
            return .init(
                userMessage: "No hay conexión a internet. Revisa tu red e inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .timeout:
            return .init(
                userMessage: "El servidor tardó demasiado en responder. Inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        case .serverUnreachable:
            return .init(
                userMessage: "No se pudo contactar al servidor. Inténtalo de nuevo.",
                display: .alert,
                showsCode: true
            )
        }
    }
}

extension AppError {
    static func ne(
        _ code: NetworkErrorCode,
        debugDetail: String? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        AppError(
            category: .network,
            code: code.rawValue,
            descriptor: code.descriptor,
            debugDetail: debugDetail,
            underlyingCode: underlyingCode
        )
    }
}
