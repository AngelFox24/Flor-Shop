import Foundation
import FlorShopDTOs

struct Invitation: Identifiable, Equatable, Hashable {
    let id: UUID
    let invitationCic: String
    let email: String
    let invitedByEmployeeName: String
    let invitedByEmployeeLastName: String
    let roleName: String
    let expiredAt: Date
}

extension InvitationClientDTO {
    func toModel() -> Invitation {
        Invitation(
            id: UUID(),
            invitationCic: invitationCic,
            email: email,
            invitedByEmployeeName: invitedByEmployee.name,
            invitedByEmployeeLastName: invitedByEmployee.lastName,
            roleName: role.roleName,
            expiredAt: expiredAt
        )
    }
}

extension Array where Element == InvitationClientDTO {
    func toListModel() -> [Invitation] {
        return self.compactMap {$0.toModel()}
    }
}
