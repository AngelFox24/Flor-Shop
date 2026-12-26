import Foundation

@Observable
final class SyncViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?

    private var activeFailure: AppError?

    func observe(
        powerSyncService: PowerSyncService,
        onLogout: @escaping () -> Void
    ) async {
        activeFailure = nil
        dismissAlert()

        for await event in await powerSyncService.observeEvents() {
            if Task.isCancelled { break }
            switch event {
            case .failed(let appError):
                guard activeFailure == nil else { continue }
                AppLogger.log(appError, context: "SyncViewModel.observe")
                activeFailure = appError
                presentSyncFailure(appError, onLogout: onLogout)
            case .connected:
                guard activeFailure != nil else { continue }
                activeFailure = nil
                dismissAlert()
            }
        }

        if Task.isCancelled {
            activeFailure = nil
            dismissAlert()
        }
    }

    private func presentSyncFailure(
        _ appError: AppError,
        onLogout: @escaping () -> Void
    ) {
        showAlert(alertInfo: AlertInfo(
            tittle: appError.descriptor.title,
            message: appError.userMessage,
            mainButton: AlertInfo.ButtonConfig(
                text: "Cerrar sesión",
                action: { [weak self] in
                    self?.dismissAlert()
                    onLogout()
                }
            )
        ))
    }
}
