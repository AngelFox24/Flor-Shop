import Foundation
import FlorShopDTOs

nonisolated struct EmployeeIdentity: Identifiable, Sendable {
    var id: UUID
    let provider: AuthProvider
    let email: String
}
