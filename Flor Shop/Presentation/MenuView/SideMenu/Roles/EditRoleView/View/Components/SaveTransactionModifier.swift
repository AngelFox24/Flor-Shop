import SwiftUI

struct SaveTransactionModifier<VM: SaveTransactionHandling>: ViewModifier {
    let viewModel: VM
    let action: @MainActor () async -> Void

    func body(content: Content) -> some View {
        content.task(id: viewModel.saveTransactionState) {
            defer { viewModel.finishTransaction() }
            guard case .save = viewModel.saveTransactionState else { return }
            await action()
        }
    }
}

extension View {
    func saveTransactionTask<VM: SaveTransactionHandling>(
        _ viewModel: VM,
        action: @escaping @MainActor () async -> Void
    ) -> some View {
        modifier(SaveTransactionModifier(viewModel: viewModel, action: action))
    }
}
