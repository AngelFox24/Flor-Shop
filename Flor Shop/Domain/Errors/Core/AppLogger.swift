import Foundation
import OSLog

nonisolated enum AppLogger {
    private static let logger = Logger(
        subsystem: AppConfig.bundleID,
        category: "AppError"
    )

    static func log(_ error: AppError, context: String) {
        let detail = error.debugDetail ?? "sin detalle"
        let underlying = error.underlyingCode.map(String.init) ?? "nil"
        logger.error(
            "code=\(error.fullCode, privacy: .public) context=\(context, privacy: .public) underlying=\(underlying, privacy: .public) detail=\(detail, privacy: .private)"
        )
    }
}
