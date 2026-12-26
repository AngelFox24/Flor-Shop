import Foundation
import FlorShopDTOs

nonisolated struct AppError: Error, Sendable, Equatable, LocalizedError {
    let origin: ErrorOrigin
    let category: ErrorCategory
    let code: Int
    let descriptor: ErrorDescriptor
    let action: AppErrorAction
    /// Mensaje técnico del backend o detalle local. Solo para logs; nunca se muestra.
    let technicalMessage: String?
    /// `requestId` del backend. Solo para logs/soporte.
    let requestId: String?
    /// Status HTTP original si el error vino de `HTTPError`.
    let statusCode: Int?
    /// Código original de transporte/SO (`URLError.code`, `OSStatus`, etc.).
    let underlyingCode: Int?
    /// Envelope crudo si el servidor devolvió `APIErrorResponse`.
    let rawServerError: APIErrorResponse?
    let isGenericFallback: Bool
    /// Servicio remoto que originó un error de red, si aplica.
    let networkService: NetworkService?

    /// Código visible: "S-AE-005", "C-NE-001", etc.
    var fullCode: String {
        "\(origin.rawValue)-\(category.rawValue)-\(String(format: "%03d", code))"
    }

    var userMessage: String {
        descriptor.showsCode
            ? "[\(fullCode)] \(descriptor.userMessage)"
            : descriptor.userMessage
    }

    var errorDescription: String? { userMessage }
}

// MARK: - Client errors

nonisolated extension AppError {
    static func clientAuth(
        _ code: AuthErrorCode,
        userMessage: String? = nil,
        technicalMessage: String? = nil,
        requestId: String? = nil,
        statusCode: Int? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        makeClient(
            code,
            category: AuthErrorCode.category,
            userMessage: userMessage,
            technicalMessage: technicalMessage,
            requestId: requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode
        )
    }

    static func clientBusiness(
        _ code: BusinessErrorCode,
        userMessage: String? = nil,
        technicalMessage: String? = nil,
        requestId: String? = nil,
        statusCode: Int? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        makeClient(
            code,
            category: BusinessErrorCode.category,
            userMessage: userMessage,
            technicalMessage: technicalMessage,
            requestId: requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode
        )
    }

    static func clientNetwork(
        _ code: NetworkErrorCode,
        service: NetworkService = .api,
        userMessage: String? = nil,
        technicalMessage: String? = nil,
        requestId: String? = nil,
        statusCode: Int? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        makeClient(
            code,
            category: NetworkErrorCode.category,
            userMessage: userMessage,
            technicalMessage: technicalMessage,
            requestId: requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode,
            descriptor: code.descriptor(for: service),
            networkService: service
        )
    }

    static func clientSystem(
        _ code: SystemErrorCode,
        userMessage: String? = nil,
        technicalMessage: String? = nil,
        requestId: String? = nil,
        statusCode: Int? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        makeClient(
            code,
            category: SystemErrorCode.category,
            userMessage: userMessage,
            technicalMessage: technicalMessage,
            requestId: requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode
        )
    }

    private static func makeClient<Code: AppErrorCode>(
        _ code: Code,
        category: ErrorCategory,
        userMessage: String?,
        technicalMessage: String?,
        requestId: String?,
        statusCode: Int?,
        underlyingCode: Int?,
        descriptor: ErrorDescriptor? = nil,
        networkService: NetworkService? = nil
    ) -> AppError {
        let base = descriptor ?? code.descriptor
        let descriptor = ErrorDescriptor(
            title: base.title,
            userMessage: userMessage ?? base.userMessage,
            display: base.display,
            showsCode: base.showsCode
        )
        let isGenericFallback: Bool
        if let systemCode = code as? SystemErrorCode {
            isGenericFallback = systemCode == .internalError || systemCode == .unknown
        } else {
            isGenericFallback = false
        }
        return AppError(
            origin: .client,
            category: category,
            code: code.rawValue,
            descriptor: descriptor,
            action: code.action,
            technicalMessage: technicalMessage,
            requestId: requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode,
            rawServerError: nil,
            isGenericFallback: isGenericFallback,
            networkService: networkService
        )
    }
}

// MARK: - Server errors

nonisolated extension AppError {
    static func serverAuth(
        _ code: ServerAuthErrorCode,
        statusCode: Int?,
        technicalMessage: String?,
        requestId: String?,
        raw: APIErrorResponse
    ) -> AppError {
        guard code != .unknown else {
            return unknownServer(
                raw,
                statusCode: statusCode,
                technicalMessage: technicalMessage,
                requestId: requestId
            )
        }
        return AppError(
            origin: .server,
            category: .auth,
            code: code.rawValue,
            descriptor: code.descriptor(statusCode: statusCode),
            action: code.action,
            technicalMessage: technicalMessage,
            requestId: requestId ?? raw.requestId,
            statusCode: statusCode,
            underlyingCode: nil,
            rawServerError: raw,
            isGenericFallback: false,
            networkService: nil
        )
    }

    static func serverBusiness(
        _ code: ServerBusinessErrorCode,
        statusCode: Int?,
        technicalMessage: String?,
        requestId: String?,
        raw: APIErrorResponse
    ) -> AppError {
        guard code != .unknown else {
            return unknownServer(
                raw,
                statusCode: statusCode,
                technicalMessage: technicalMessage,
                requestId: requestId
            )
        }
        return AppError(
            origin: .server,
            category: .business,
            code: code.rawValue,
            descriptor: code.descriptor(statusCode: statusCode),
            action: .none,
            technicalMessage: technicalMessage,
            requestId: requestId ?? raw.requestId,
            statusCode: statusCode,
            underlyingCode: nil,
            rawServerError: raw,
            isGenericFallback: false,
            networkService: nil
        )
    }

    static func unknownServer(
        _ raw: APIErrorResponse?,
        statusCode: Int?,
        technicalMessage: String?,
        requestId: String? = nil,
        underlyingCode: Int? = nil
    ) -> AppError {
        let resolvedTechnicalMessage: String
        if let technicalMessage {
            resolvedTechnicalMessage = technicalMessage
        } else if let raw {
            resolvedTechnicalMessage = "Unknown server error type=\(raw.type) code=\(raw.code) message=\(raw.message ?? "nil") status=\(statusCode.map(String.init) ?? "nil")"
        } else {
            resolvedTechnicalMessage = "HTTP \(statusCode.map(String.init) ?? "nil") sin envelope decodificable"
        }
        let descriptor = SystemErrorCode.unknown.descriptor
        return AppError(
            origin: .client,
            category: .system,
            code: SystemErrorCode.unknown.rawValue,
            descriptor: descriptor,
            action: .none,
            technicalMessage: resolvedTechnicalMessage,
            requestId: raw?.requestId ?? requestId,
            statusCode: statusCode,
            underlyingCode: underlyingCode,
            rawServerError: raw,
            isGenericFallback: true,
            networkService: nil
        )
    }
}
