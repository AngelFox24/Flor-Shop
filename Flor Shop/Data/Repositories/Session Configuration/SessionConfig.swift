import Foundation

nonisolated struct SessionConfig: Codable, Equatable, Sendable {
    let companyCic: String
    let subsidiaryCic: String
    let employeeCic: String
}
