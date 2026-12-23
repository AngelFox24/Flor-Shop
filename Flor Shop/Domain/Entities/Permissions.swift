import Foundation
import FlorShopDTOs

nonisolated struct Permissions: Identifiable, Equatable, Hashable, Sendable {
    var id: UUID
    let name: String
    var key: PermissionKey
}
