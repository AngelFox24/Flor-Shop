import Foundation

final class LazyViewModel<ViewModel: AnyObject> {
    private let factory: @MainActor () -> ViewModel
    private var stored: ViewModel?

    init(factory: @escaping @MainActor () -> ViewModel) {
        self.factory = factory
    }

    var value: ViewModel {
        if let stored {
            return stored
        }
        let created = factory()
        stored = created
        return created
    }

    func replace(with viewModel: ViewModel) {
        stored = viewModel
    }
}
