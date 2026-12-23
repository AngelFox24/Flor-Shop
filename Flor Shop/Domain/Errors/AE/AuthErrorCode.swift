import Foundation

nonisolated enum AuthErrorCode: Int, AppErrorCode {
    case sessionExpired = 1
    case tokenMissing = 2
    case refreshTokenMissing = 3
    case refreshFailed = 4

    static let category: ErrorCategory = .auth

    var descriptor: ErrorDescriptor {
        switch self {
        case .sessionExpired, .tokenMissing:
            return .init(
                userMessage: "Tu sesión ha expirado. Inicia sesión nuevamente para continuar.",
                display: .alert,
                showsCode: true
            )
        case .refreshTokenMissing:
            return .init(
                userMessage: "Tu sesión ha expirado. Inicia sesión nuevamente.",
                display: .alert,
                showsCode: true
            )
        case .refreshFailed:
            return .init(
                userMessage: "No pudimos renovar tu sesión. Inicia sesión nuevamente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}

extension AppError {
    static func ae(
        _ code: AuthErrorCode,
        debugDetail: String? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        AppError(
            category: .auth,
            code: code.rawValue,
            descriptor: code.descriptor,
            debugDetail: debugDetail,
            underlyingCode: underlyingCode
        )
    }
}
