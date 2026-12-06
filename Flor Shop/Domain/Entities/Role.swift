import Foundation
import FlorShopDTOs

struct Role: Identifiable {
    var id: UUID
    let roleCic: String
    var roleName: String
    var isActive: Bool
    var permissions: [Permissions]
}
