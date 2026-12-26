import Foundation
import OSLog

nonisolated enum AppLogger {
    private static let logger = Logger(
        subsystem: AppConfig.bundleID,
        category: "AppError"
    )

    static func log(_ error: AppError, context: String) {
        let status = error.statusCode.map(String.init) ?? "nil"
        let underlying = error.underlyingCode.map(String.init) ?? "nil"
        let requestId = error.requestId ?? "nil"
        let service = error.networkService?.rawValue ?? "nil"
        let technical = error.technicalMessage ?? "nil"
        let rawType = error.rawServerError?.type ?? "nil"
        let rawCode = error.rawServerError?.code.description ?? "nil"
        let rawMessage = error.rawServerError?.message ?? "nil"
        let rawRequestId = error.rawServerError?.requestId ?? "nil"

        let publicLine = "code=\(error.fullCode) context=\(context) status=\(status) underlying=\(underlying) networkService=\(service) requestId=\(requestId) rawType=\(rawType) rawCode=\(rawCode) rawRequestId=\(rawRequestId)"

        let isErrorLevel = (error.statusCode ?? 0) >= 500
            || error.isGenericFallback
            || error.category == .system
        if isErrorLevel {
            logger.error("\(publicLine, privacy: .public) technical=\(technical, privacy: .private) rawMessage=\(rawMessage, privacy: .private)")
        } else {
            logger.warning("\(publicLine, privacy: .public) technical=\(technical, privacy: .private) rawMessage=\(rawMessage, privacy: .private)")
        }
    }

    static func log(_ error: any Error, context: String) {
        guard let appError = ErrorMapper.map(error) else { return }
        log(appError, context: context)
    }
}
