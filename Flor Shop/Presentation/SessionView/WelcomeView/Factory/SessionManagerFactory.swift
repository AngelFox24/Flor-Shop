struct SessionManagerFactory {
    static func getSessionManager() -> SessionManager {
        return SessionManager(
            sessionRepository: getSessionRepository()
        )
    }
    //Repositories
    static private func getSessionRepository() -> any SessionRepository {
        return AppContainer.shared.sessionRepository
    }
}
