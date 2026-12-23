import Foundation

nonisolated struct AppError: Error, Sendable, Equatable, LocalizedError {
    let category: ErrorCategory
    let code: Int
    let descriptor: ErrorDescriptor
    /// Detalle técnico solo para logs; nunca se muestra al usuario.
    let debugDetail: String?
    /// Código original: URLError.code, HTTP status, OSStatus, etc.
    let underlyingCode: Int?

    init(
        category: ErrorCategory,
        code: Int,
        descriptor: ErrorDescriptor,
        debugDetail: String? = nil,
        underlyingCode: Int? = nil
    ) {
        self.category = category
        self.code = code
        self.descriptor = descriptor
        self.debugDetail = debugDetail
        self.underlyingCode = underlyingCode
    }

    /// Código visible: "BE - 001", "SE - 004"...
    var fullCode: String {
        "\(category.rawValue) - \(String(format: "%03d", code))"
    }

    var userMessage: String {
        descriptor.showsCode
            ? "[\(fullCode)] \(descriptor.userMessage)"
            : descriptor.userMessage
    }

    var errorDescription: String? { userMessage }
}
