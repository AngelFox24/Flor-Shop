import Foundation

nonisolated struct ErrorDescriptor: Sendable, Equatable {
    let userMessage: String
    let display: ErrorDisplayMode
    let showsCode: Bool
}
