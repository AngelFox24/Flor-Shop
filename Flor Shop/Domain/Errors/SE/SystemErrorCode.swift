import Foundation

nonisolated enum SystemErrorCode: Int, AppErrorCode {
    case unexpected = 1
    case keychainReadFailed = 2
    case keychainSaveFailed = 3
    case tokenDecodeFailed = 4
    case databaseReadFailed = 5
    case databaseWriteFailed = 6
    case responseDecodeFailed = 7
    case fileOperationFailed = 8
    case imageProcessingFailed = 9

    static let category: ErrorCategory = .system

    var descriptor: ErrorDescriptor {
        switch self {
        case .unexpected, .databaseReadFailed, .databaseWriteFailed,
             .responseDecodeFailed, .fileOperationFailed, .imageProcessingFailed:
            return .init(
                userMessage: "Ocurrió un error inesperado. Si persiste, comparte este código con soporte.",
                display: .alert,
                showsCode: true
            )
        case .keychainReadFailed, .keychainSaveFailed:
            return .init(
                userMessage: "No pudimos acceder a los datos seguros del dispositivo. Intenta reiniciar la app.",
                display: .alert,
                showsCode: true
            )
        case .tokenDecodeFailed:
            return .init(
                userMessage: "Tu sesión no se pudo leer correctamente. Inicia sesión nuevamente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}

extension AppError {
    static func se(
        _ code: SystemErrorCode,
        debugDetail: String? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        AppError(
            category: .system,
            code: code.rawValue,
            descriptor: code.descriptor,
            debugDetail: debugDetail,
            underlyingCode: underlyingCode
        )
    }
}
