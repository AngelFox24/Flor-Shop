import Foundation

@Observable
final class AppErrorHandler {
    static let shared = AppErrorHandler()

    private weak var sessionViewModel: SessionViewModel?

    private init() {}

    func register(sessionViewModel: SessionViewModel) {
        self.sessionViewModel = sessionViewModel
    }

    func handle(
        _ error: any Error,
        file: StaticString = #fileID,
        line: UInt = #line,
        function: StaticString = #function,
        present: ((AppError) -> Void)? = nil
    ) async {
        let context = "\(file):\(line) \(function)"
        guard let appError = ErrorMapper.map(error, file: file, line: line, function: function) else { return }

        AppLogger.log(appError, context: context)

        switch appError.action {
        case .none:
            presentIfNeeded(appError, present: present)
        case .logout:
            let hadActiveSession: Bool
            if let sessionViewModel {
                hadActiveSession = await sessionViewModel.handleForcedLogout()
            } else {
                await TokenManager.shared.clearAll()
                hadActiveSession = false
            }
            if !hadActiveSession {
                presentIfNeeded(appError, present: present)
            }
        }
    }

    private func presentIfNeeded(_ appError: AppError, present: ((AppError) -> Void)?) {
        guard appError.descriptor.display == .alert else { return }
        present?(appError)
    }
}
