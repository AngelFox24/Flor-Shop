import Foundation
import FlorShopDTOs

nonisolated struct Role: Identifiable, Equatable, Hashable, Sendable {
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
