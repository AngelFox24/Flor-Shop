import Foundation
import FlorShopDTOs

nonisolated struct RegisterStuffs: Sendable {
    let company: Company
    let subsidiary: Subsidiary
    let roleCic: String
    let authProvider: AuthProvider
    let token: String
}
