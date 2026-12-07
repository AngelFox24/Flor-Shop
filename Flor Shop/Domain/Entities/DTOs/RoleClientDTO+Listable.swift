import Foundation
import FlorShopDTOs

extension RoleClientDTO: Listable {
    var identifier: String { self.roleCic }
    var name: String { self.roleName }
}
