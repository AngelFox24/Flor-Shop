import Foundation

nonisolated protocol LocalSessionManager: Sendable {
    func loadSession() -> SessionConfig?
    func saveSession(_ session: SessionConfig)
    func clear()
}

nonisolated final class LocalSessionManagerMock: LocalSessionManager {
    func loadSession() -> SessionConfig? { nil }
    func saveSession(_ session: SessionConfig) { }
    func clear() { }
}

nonisolated final class LocalSessionManagerImpl: LocalSessionManager {
    private var defaults: UserDefaults { .standard }
    
    func loadSession() -> SessionConfig? {
        guard let data = defaults.data(forKey: "session") else { return nil }
        return try? JSONDecoder().decode(SessionConfig.self, from: data)
    }
    
    func saveSession(_ session: SessionConfig) {
        if let data = try? JSONEncoder().encode(session) {
            defaults.set(data, forKey: "session")
        }
    }
    
    func clear() {
        defaults.removeObject(forKey: "session")
    }
}
