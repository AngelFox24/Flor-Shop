import Foundation
import FlorShopDTOs

struct EmployeeIdentity: Identifiable {
    var id: UUID
    let provider: AuthProvider
    let email: String
}
