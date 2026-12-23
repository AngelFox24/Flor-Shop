import Foundation

nonisolated protocol LogOutUseCase: Sendable {
    func execute()
}

nonisolated final class LogOutRemoteInteractor: LogOutUseCase {
    func execute() {
    }
}

nonisolated final class LogOutInteractor: LogOutUseCase {
    func execute() {
    }
}
