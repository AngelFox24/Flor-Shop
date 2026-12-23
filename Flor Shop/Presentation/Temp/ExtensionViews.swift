import SwiftUI

extension View {
    func showProgress(_ isPresented: Bool) -> some View {
        self.overlay {
            if isPresented {
                LoadingView()
            }
        }
    }
}

@MainActor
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

/// Crea un ViewModel de forma síncrona y perezosa una sola vez, sin mostrar
/// un loader. El contenido recibe el ViewModel y un Binding no opcional.
@MainActor
struct ViewModelView<ViewModel: AnyObject, Content: View>: View {
    @State private var holder: LazyViewModel<ViewModel>
    private let content: (ViewModel, Binding<ViewModel>) -> Content
    private let factory: @MainActor () -> ViewModel

    init(
        @ViewBuilder content: @escaping (ViewModel, Binding<ViewModel>) -> Content,
        factory: @escaping @MainActor () -> ViewModel
    ) {
        self.content = content
        self.factory = factory
        _holder = State(initialValue: LazyViewModel(factory: factory))
    }

    var body: some View {
        let viewModel = holder.value

        content(
            viewModel,
            Binding(
                get: { holder.value },
                set: { holder.replace(with: $0) }
            )
        )
    }
}
