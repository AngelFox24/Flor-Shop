import Foundation
import FlorShopDTOs

struct Role: Identifiable, Equatable, Hashable {
    var id: UUID
    let roleCic: String
    var roleName: String
    var isActive: Bool
    var isSystemRole: Bool
    var permissions: [Permissions]
}

extension Role: Listable {
    var identifier: String { self.roleCic }
    var name: String { self.roleName }
}
