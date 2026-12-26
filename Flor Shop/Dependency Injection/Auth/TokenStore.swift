import Foundation
import Security
import FlorShopDTOs

nonisolated final class TokenStore: Sendable {
    private var service: String {
        Bundle.main.bundleIdentifier ?? "app"
    }

    func query(identifier: TokenRefresableIdentifier) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: identifier.identifier]
    }

    func load(identifier: TokenRefresableIdentifier) async throws -> TokenRefreshable? {
        var q = query(identifier: identifier)
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        q[kSecReturnData as String] = kCFBooleanTrue
        var item: CFTypeRef?
        let status = SecItemCopyMatching(q as CFDictionary, &item)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw AppError.clientSystem(
                .keychainReadFailed,
                technicalMessage: "TokenStore.load SecItemCopyMatching failed for \(identifier.identifier): OSStatus \(status)",
                underlyingCode: Int(status)
            )
        }

        guard let data = item as? Data else {
            throw AppError.clientAuth(
                .sessionMissing,
                technicalMessage: "TokenStore.load no data for \(identifier.identifier)",
                underlyingCode: Int(status)
            )
        }

        do {
            return try JSONDecoder().decode(TokenRefreshable.self, from: data)
        } catch {
            throw AppError.clientAuth(
                .sessionMissing,
                technicalMessage: "TokenStore.load decode failed for \(identifier.identifier): \(String(reflecting: error))",
                underlyingCode: Int(status)
            )
        }
    }

    func save(_ tokens: TokenRefreshable) async throws {
        let data: Data
        do {
            data = try JSONEncoder().encode(tokens)
        } catch {
            throw AppError.clientSystem(
                .keychainSaveFailed,
                technicalMessage: "TokenStore.save encode failed: \(String(reflecting: error))"
            )
        }

        var q = query(identifier: tokens.identifier)
        let existsStatus = SecItemCopyMatching(q as CFDictionary, nil)

        if existsStatus == errSecSuccess {
            let update: [String: Any] = [kSecValueData as String: data]
            let status = SecItemUpdate(q as CFDictionary, update as CFDictionary)
            guard status == errSecSuccess else {
                throw AppError.clientSystem(
                    .keychainSaveFailed,
                    technicalMessage: "TokenStore.save SecItemUpdate failed for \(tokens.identifier.identifier): OSStatus \(status)",
                    underlyingCode: Int(status)
                )
            }
            return
        }

        q[kSecValueData as String] = data
        let status = SecItemAdd(q as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw AppError.clientSystem(
                .keychainSaveFailed,
                technicalMessage: "TokenStore.save SecItemAdd failed for \(tokens.identifier.identifier): OSStatus \(status)",
                underlyingCode: Int(status)
            )
        }
    }

    func clear(identifier: TokenRefresableIdentifier) async throws {
        let q = query(identifier: identifier)
        let status = SecItemDelete(q as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AppError.clientSystem(
                .keychainSaveFailed,
                technicalMessage: "TokenStore.clear SecItemDelete failed for \(identifier.identifier): OSStatus \(status)",
                underlyingCode: Int(status)
            )
        }
    }

    func clearAll() async throws {
        let q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        let status = SecItemDelete(q as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AppError.clientSystem(
                .keychainSaveFailed,
                technicalMessage: "TokenStore.clearAll SecItemDelete failed: OSStatus \(status)",
                underlyingCode: Int(status)
            )
        }
    }
}
