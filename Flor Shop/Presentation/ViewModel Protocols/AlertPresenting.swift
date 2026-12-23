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
    ) {
        if error is CancellationError { return }

        let context = "\(file):\(line) \(function)"
        guard let appError = ErrorMapper.map(error, file: file, line: line, function: function) else { return }

        AppLogger.log(appError, context: context)

        switch appError.descriptor.display {
        case .silent:
            return
        case .alert:
            showAlert(alertInfo: AlertInfo(
                tittle: appError.category == .business ? "No se pudo completar" : "Ocurrió un problema",
                message: appError.userMessage,
                mainButton: AlertInfo.ButtonConfig(
                    text: "Aceptar",
                    action: { [weak self] in
                        self?.dismissAlert()
                    }
                )))
        }
    }
}
