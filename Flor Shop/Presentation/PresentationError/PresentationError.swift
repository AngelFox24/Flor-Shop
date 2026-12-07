import Foundation

enum PresentationError: LocalizedError {
    case imcompleteFields(String)  // Cuando no hay stock del producto solicitado
    var errorDescription: String? {
        switch self {
        case .imcompleteFields(let message):
            return message
        }
    }
}
