import Foundation
import FlorShopDTOs

extension RoleClientDTO: Listable {
    var id: String {
        self.roleCic
    }
    
    var name: String {
        self.roleName
    }
}
