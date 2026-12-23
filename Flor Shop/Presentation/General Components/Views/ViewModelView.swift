import SwiftUI

/// Crea un ViewModel de forma síncrona y perezosa una sola vez, sin mostrar
/// un loader. El contenido recibe el ViewModel y un Binding no opcional.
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
