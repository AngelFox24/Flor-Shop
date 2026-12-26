import SwiftUI
import GoogleSignIn
import GoogleSignInSwift
import FlorShopDTOs
import AVFoundation

struct GoogleSingInButton: View {
    @Environment(OverlayViewModel.self) var overlayViewModel
    @State private var audioPlayer: AVAudioPlayer? = nil
    let action: (String) -> Void
    var body: some View {
        Button(action: handleSignInButton) {
            CustomButton2(text: "Continuar con Google", backgroudColor: Color("color_secondary"), minWidthC: 250)
                .foregroundColor(Color(.black))
        }
    }
    private func playSound(named fileName: String) {
        var soundURL: URL?
        soundURL = Bundle.main.url(forResource: fileName, withExtension: "mp3")
        guard let url = soundURL else {
            print("No se pudo encontrar el archivo de sonido.")
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            if let appError = ErrorMapper.map(error) {
                AppLogger.log(appError, context: "GoogleSingInButton.playSound")
            }
        }
    }
    private func handleSignInButton() {
        let loadingId = self.overlayViewModel.showLoading(origin: "[GoogleSingInButton]")
        Task {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
                self.overlayViewModel.endLoading(id: loadingId, origin: "[GoogleSingInButton]")
                await self.overlayViewModel.handle(
                    AppError.clientSystem(.internalError, technicalMessage: "[GoogleSingInButton] There is no active window scene")
                )
                return
            }
            guard let rootViewController = windowScene.windows.first(where: { $0.isKeyWindow })?
                .rootViewController
            else {
                self.overlayViewModel.endLoading(id: loadingId, origin: "[GoogleSingInButton]")
                await self.overlayViewModel.handle(
                    AppError.clientSystem(.internalError, technicalMessage: "[GoogleSingInButton] There is no key window or root view controller")
                )
                return
            }
            do {
                let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
                guard let token = result.user.idToken?.tokenString else {
                    throw AppError.clientAuth(
                        .authProviderFailed,
                        technicalMessage: "[GoogleSingInButton] Google idToken is nil"
                    )
                }
                self.overlayViewModel.endLoading(id: loadingId, origin: "[GoogleSingInButton]")
                self.action(token)
            } catch {
                self.overlayViewModel.endLoading(id: loadingId, origin: "[GoogleSingInButton]")
                if let appError = error as? AppError {
                    await self.overlayViewModel.handle(appError)
                } else {
                    await self.overlayViewModel.handle(
                        AppError.clientAuth(
                            .authProviderFailed,
                            technicalMessage: "[GoogleSingInButton] GoogleSignIn failed: \(String(reflecting: error))"
                        )
                    )
                }
            }
        }
    }
}

#Preview {
    WelcomeView()
}
