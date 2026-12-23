import SwiftUI

struct LaunchScreenView: View {
    @Binding var viewModel: VersionCheckViewModel
    init(viewModel: Binding<VersionCheckViewModel>) {
        print("[LaunchScreenView] Init.")
        self._viewModel = viewModel
    }
    var body: some View {
        LoadingScreenView()
            .alert(alert: $viewModel.alert, alertInfo: viewModel.alertInfo)
//            .task {
//                await self.viewModel.checkVersion()
//            }
    }
}
struct LoadingScreenView: View {
    @State private var rotationAngle: Angle = .zero
    init() {
        print("[LoadingScreenView] Init.")
    }
    var body: some View {
        ZStack {
            Color.launchBackground
                .edgesIgnoringSafeArea(.all)
            Image("logo")
                .phaseAnimator([false, true]) { content, phase in
                    content.scaleEffect(phase ? 0.8 : 1)
                } animation: { _ in
                    .spring(duration: 0.65)
                }
                .rotationEffect(rotationAngle)
        }
        .onAppear {
            withAnimation(Animation.linear(duration: 6.0).repeatForever(autoreverses: false)) {
                rotationAngle = .degrees(-360)
            }
        }
    }
}
struct LoadingFotoView: View {
    @State private var rotationAngle: Angle = .zero
    var size: CGFloat = 105
    var body: some View {
        VStack(spacing: 0, content: {
            ZStack {
                Color.launchBackground
                    .opacity(0.8)
                Image("logo")
                    .resizable()
                    .phaseAnimator([false, true]) { content, phase in
                        content.scaleEffect(phase ? 0.8 : 1)
                    } animation: { _ in
                        .spring(duration: 0.65)
                    }
                    .rotationEffect(rotationAngle)
            }
            .onAppear {
                withAnimation(Animation.linear(duration: 6.0).repeatForever(autoreverses: false)) {
                    rotationAngle = .degrees(-360)
                }
            }
        })
        .frame(width: size, height: size)
    }
}

#Preview {
    @Previewable @State var viewModel = VersionCheckViewModelFactory.getViewModel()
    LaunchScreenView(viewModel: $viewModel)
}
