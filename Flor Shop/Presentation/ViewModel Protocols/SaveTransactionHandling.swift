import Foundation

enum SaveTransaction: Equatable {
    case none
    case save
}

protocol SaveTransactionHandling: AnyObject {
    var isLoading: Bool { get set }
    var saveTransactionState: SaveTransaction { get set }
    func saveTransaccion()
    func finishTransaction()
}

extension SaveTransactionHandling {
    func saveTransaccion() {
        guard !isLoading else { return }
        isLoading = true
        saveTransactionState = .save
    }

    func finishTransaction() {
        saveTransactionState = .none
        isLoading = false
    }
}
