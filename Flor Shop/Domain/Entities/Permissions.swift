import Foundation
import FlorShopDTOs

struct Permissions: Identifiable {
    var id: UUID
    let name: String
    var key: PermissionKey
}
