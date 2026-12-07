import Foundation
import FlorShopDTOs

struct Permissions: Identifiable, Equatable, Hashable {
    var id: UUID
    let name: String
    var key: PermissionKey
}
