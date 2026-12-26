import Foundation

nonisolated struct ErrorDescriptor: Sendable, Equatable {
    let title: String
    let userMessage: String
    let display: ErrorDisplayMode
    let showsCode: Bool
}
