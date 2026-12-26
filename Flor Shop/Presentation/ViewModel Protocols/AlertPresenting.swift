import Foundation

protocol AlertPresenting: AnyObject {
    var alert: Bool { get set }
    var alertInfo: AlertInfo? { get set }
    func showAlert(alertInfo: AlertInfo) async
    func dismissAlert()
}

extension AlertPresenting {
    func showAlert(alertInfo: AlertInfo) {
        self.alertInfo = alertInfo
        self.alert = true
    }

    func dismissAlert() {
        self.alertInfo = nil
        self.alert = false
    }
}

extension AlertPresenting {
    func handle(
        _ error: any Error,
        file: StaticString = #fileID,
        line: UInt = #line,
        function: StaticString = #function
    ) async {
        await AppErrorHandler.shared.handle(
            error,
            file: file,
            line: line,
            function: function,
            present: { [weak self] appError in
                guard let self else { return }
                self.showAlert(alertInfo: AlertInfo(
                    tittle: appError.descriptor.title,
                    message: appError.userMessage,
                    mainButton: AlertInfo.ButtonConfig(
                        text: "Aceptar",
                        action: { [weak self] in
                            self?.dismissAlert()
                        }
                    )
                ))
            }
        )
    }
}
