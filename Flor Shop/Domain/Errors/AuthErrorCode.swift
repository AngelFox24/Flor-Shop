import Foundation
import FlorShopDTOs

nonisolated enum AuthErrorCode: Int, AppErrorCode {
    case sessionMissing = 1
    case authProviderFailed = 2

    static let category: ErrorCategory = .auth

    var action: AppErrorAction {
        switch self {
        case .sessionMissing:
            return .logout
        case .authProviderFailed:
            return .none
        }
    }

    var descriptor: ErrorDescriptor {
        switch self {
        case .sessionMissing:
            return .init(
                title: "Sesión requerida",
                userMessage: "Tu sesión no es válida o ha expirado. Inicia sesión nuevamente.",
                display: .alert,
                showsCode: true
            )
        case .authProviderFailed:
            return .init(
                title: "Inicio de sesión",
                userMessage: "No se pudo iniciar sesión con Google. Inténtalo nuevamente.",
                display: .alert,
                showsCode: true
            )
        }
    }
}
