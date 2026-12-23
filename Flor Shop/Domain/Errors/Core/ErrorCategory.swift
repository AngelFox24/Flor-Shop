import Foundation

nonisolated enum ErrorCategory: String, Sendable, CaseIterable {
    case business = "BE"
    case network = "NE"
    case auth = "AE"
    case system = "SE"
}
