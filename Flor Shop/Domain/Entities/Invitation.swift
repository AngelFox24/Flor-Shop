import Foundation
import FlorShopDTOs

nonisolated struct Invitation: Identifiable, Equatable, Hashable, Sendable {
    let id: UUID
    let invitationCic: String
    let email: String
    let invitedByEmployeeName: String
    let invitedByEmployeeLastName: String
    let roleName: String
    let expiredAt: Date
}

nonisolated extension InvitationClientDTO {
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

nonisolated extension Array where Element == InvitationClientDTO {
    func toListModel() -> [Invitation] {
        return self.compactMap {$0.toModel()}
    }
}
