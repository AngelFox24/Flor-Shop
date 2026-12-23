import SwiftUI

struct LoadingView: View {
    @State private var rotationAngle: Angle = .zero
    var body: some View {
        Image("logo")
            .phaseAnimator([false, true]) { content, phase in
                content.scaleEffect(phase ? 0.8 : 1)
            } animation: { _ in
                .spring(duration: 0.65)
            }
            .rotationEffect(rotationAngle)
            .onAppear {
                withAnimation(Animation.linear(duration: 6.0).repeatForever(autoreverses: false)) {
                    rotationAngle = .degrees(-360)
                }
            }
    }
}

#Preview {
    LoadingView()
}
