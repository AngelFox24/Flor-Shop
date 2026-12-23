import Foundation
import FlorShopDTOs

actor TokenManager {
    private var currentToken: TokenRefreshable?
    private let store: TokenStore
    private var refreshTask: Task<TokenRefreshable, any Error>?
    
    static let shared = TokenManager()
    
    private init() {
        self.store = TokenStore()
    }
    
    func save(token: TokenRefreshable) async {
        if case .scopedToken = token.identifier {
            self.currentToken = token
        }
        try? await self.store.save(token)
    }
    
    func getToken(identifier: TokenRefresableIdentifier) async throws -> TokenRefreshable? {
        var bearerToken: TokenRefreshable
        if let currentToken,
           case .scopedToken(let subsidiaryCic) = currentToken.identifier,
           subsidiaryCic == identifier.identifier {
            bearerToken = currentToken
        } else {
            guard let token = try await self.store.load(identifier: identifier) else {
                throw LocalStorageError.invalidInput("[TokenManager] refreshToken is nil")
            }
            bearerToken = token
        }
        if try await needsRefresh(token: bearerToken) {
            bearerToken = try await refreshIfNeeded(token: bearerToken, identifier: identifier)
        }
        return bearerToken
    }
    
    private func needsRefresh(token: TokenRefreshable) async throws -> Bool {
        let buffer: TimeInterval = 60
        return Date() >= token.accessTokenExpiry.addingTimeInterval(-buffer)
    }
    
    func refreshIfNeeded(token: TokenRefreshable, identifier: TokenRefresableIdentifier) async throws -> TokenRefreshable {
        if let t = refreshTask { return try await t.value }
        let task = Task<TokenRefreshable, any Error> {
            defer { Task { await clearRefreshTask() } }
            guard let newToken = try? await token.refreshToken() else {
                try await store.clear(identifier: identifier)
                throw LocalStorageError.invalidInput("[TokenManager] refreshToken is nil")
            }
            await self.save(token: newToken)
            return newToken
        }
        refreshTask = task
        return try await task.value
    }
    
    private func clearRefreshTask() async {
        refreshTask = nil
    }
}
