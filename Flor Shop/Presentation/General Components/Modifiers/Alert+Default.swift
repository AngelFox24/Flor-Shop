import SwiftUI

struct AppAlertModifier: ViewModifier {
    @Binding var alert: Bool
    let alertInfo: AlertInfo?

    func body(content: Content) -> some View {
        content
            .alert(alertInfo?.tittle ?? "Alerta", isPresented: $alert, presenting: alertInfo) { info in
                if let secondButton = info.secondButton {
                    Button {
                        secondButton.action()
                    } label: {
                        Text(secondButton.text)
                    }
                }
                Button(role: .confirm) {
                    info.mainButton.action()
                } label: {
                    Text(info.mainButton.text)
                }
            } message: { info in
                Text(info.message)
            }
    }
}

extension View {
    func alert(alert: Binding<Bool>, alertInfo: AlertInfo?) -> some View {
        modifier(AppAlertModifier(alert: alert, alertInfo: alertInfo))
    }
}
