import SwiftUI

struct ShowProgressModifier: ViewModifier {
    let isPresented: Bool

    func body(content: Content) -> some View {
        content.overlay {
            if isPresented {
                LoadingView()
            }
        }
    }
}

extension View {
    func showProgress(_ isPresented: Bool) -> some View {
        modifier(ShowProgressModifier(isPresented: isPresented))
    }
}
