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
