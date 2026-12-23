import Foundation

nonisolated enum ErrorMapper {
    /// Devuelve nil para errores que no deben mostrarse (p. ej. cancelaciones).
    static func map(
        _ error: any Error,
        file: StaticString = #fileID,
        line: UInt = #line,
        function: StaticString = #function
    ) -> AppError? {
        if error is CancellationError {
            return nil
        }

        let context = "\(file):\(line) \(function)"

        if let appError = error as? AppError {
            return appError
        }

        if let urlError = error as? URLError {
            let code: NetworkErrorCode
            switch urlError.code {
            case .networkConnectionLost:
                code = .connectionLost
            case .notConnectedToInternet:
                code = .noInternet
            case .timedOut:
                code = .timeout
            case .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed:
                code = .serverUnreachable
            default:
                code = .serverUnreachable
            }
            return AppError.ne(
                code,
                debugDetail: "\(context) URLError: \(urlError.localizedDescription)",
                underlyingCode: urlError.code.rawValue
            )
        }

        if error is DecodingError {
            return AppError.se(
                .responseDecodeFailed,
                debugDetail: "\(context) DecodingError: \(error)"
            )
        }

        return AppError.se(
            .unexpected,
            debugDetail: "\(context) Unhandled: \(String(reflecting: error))"
        )
    }
}
