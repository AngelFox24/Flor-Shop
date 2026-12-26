import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated enum ErrorMapper {
    /// Devuelve nil para errores que no deben mostrarse (p. ej. cancelaciones).
    static func map(
        _ error: any Error,
        networkService: NetworkService = .api,
        file: StaticString = #fileID,
        line: UInt = #line,
        function: StaticString = #function
    ) -> AppError? {
        if error is CancellationError {
            return nil
        }

        if let urlError = error as? URLError, urlError.code == .cancelled {
            return nil
        }

        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain,
           nsError.code == URLError.Code.cancelled.rawValue {
            return nil
        }

        if let appError = error as? AppError {
            return appError
        }

        if let httpError = error as? HTTPError {
            return mapHTTPError(httpError)
        }

        if let urlError = error as? URLError {
            return mapURLError(urlError, networkService: networkService)
        }

        if nsError.domain == NSURLErrorDomain {
            return mapURLErrorCode(
                nsError.code,
                description: nsError.localizedDescription,
                networkService: networkService
            )
        }

        if let networkError = error as? NetworkError {
            return mapNetworkError(networkError, networkService: networkService)
        }

        return AppError.clientSystem(
            .internalError,
            technicalMessage: "\(file):\(line) \(function) Unhandled: \(String(reflecting: error))"
        )
    }

    private static func mapHTTPError(_ error: HTTPError) -> AppError {
        if let response = try? JSONDecoder().decode(APIErrorResponse.self, from: error.rawBody) {
            switch response.asServerError() {
            case .auth(let code):
                return .serverAuth(
                    code,
                    statusCode: error.statusCode,
                    technicalMessage: response.message,
                    requestId: response.requestId,
                    raw: response
                )
            case .business(let code):
                return .serverBusiness(
                    code,
                    statusCode: error.statusCode,
                    technicalMessage: response.message,
                    requestId: response.requestId,
                    raw: response
                )
            case .unknown(let raw):
                return .unknownServer(
                    raw,
                    statusCode: error.statusCode,
                    technicalMessage: nil
                )
            }
        }

        // Fallback 500, 404/405 de routing o respuesta no-JSON.
        let bodySnippet = String(data: error.rawBody.prefix(512), encoding: .utf8) ?? "<binary>"
        let fallback = try? JSONDecoder().decode(FallbackErrorPayload.self, from: error.rawBody)
        let technicalMessage = [
            "HTTP \(error.statusCode) sin envelope decodificable: \(bodySnippet)",
            fallback?.message.map { "fallbackMessage=\($0)" }
        ]
        .compactMap { $0 }
        .joined(separator: " ")

        return .unknownServer(
            nil,
            statusCode: error.statusCode,
            technicalMessage: technicalMessage,
            requestId: fallback?.requestId
        )
    }

    private static func mapURLError(_ error: URLError, networkService: NetworkService) -> AppError {
        mapURLErrorCode(
            error.code.rawValue,
            description: error.localizedDescription,
            networkService: networkService
        )
    }

    private static func mapURLErrorCode(
        _ rawCode: Int,
        description: String,
        networkService: NetworkService
    ) -> AppError {
        if rawCode == URLError.Code.timedOut.rawValue {
            return .clientNetwork(
                .timeout,
                service: networkService,
                technicalMessage: "URLError timedOut: \(rawCode) - \(description)",
                underlyingCode: rawCode
            )
        }
        return .clientNetwork(
            .connectionFailed,
            service: networkService,
            technicalMessage: "URLError \(rawCode): \(description)",
            underlyingCode: rawCode
        )
    }

    private static func mapNetworkError(_ error: NetworkError, networkService: NetworkService) -> AppError {
        switch error {
        case .badURL:
            return .clientNetwork(
                .badURL,
                service: networkService,
                technicalMessage: "NetworkError.badURL"
            )
        case .invalidResponse:
            return .clientNetwork(
                .invalidResponse,
                service: networkService,
                technicalMessage: "NetworkError.invalidResponse"
            )
        case .decodingFailed(let underlying):
            return .clientSystem(
                .decodingFailed,
                technicalMessage: "NetworkError.decodingFailed: \(String(reflecting: underlying))"
            )
        case .encodingFailed(let underlying):
            return .clientSystem(
                .encodingFailed,
                technicalMessage: "NetworkError.encodingFailed: \(String(reflecting: underlying))"
            )
        }
    }
}

nonisolated private struct FallbackErrorPayload: Decodable {
    let message: String?
    let requestId: String?
}
