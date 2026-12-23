import Foundation
import FlorShopDTOs

nonisolated struct Employee: Identifiable, Sendable {
    var id: UUID
    let employeeCic: String?
    let isOwnProfile: Bool
    var name: String
    var lastName: String
    var identities: [EmployeeIdentity]
    var role: Role
    var imageUrl: String?
    var active: Bool
    var phoneNumber: String?
}

nonisolated extension Employee {
    func toEmployeeDTO() -> EmployeeServerDTO {
        return EmployeeServerDTO(
            employeeCic: employeeCic,
            name: name,
            lastName: lastName,
            phoneNumber: phoneNumber,
            roleCic: role.roleCic,
            isActive: active,
            imageUrl: imageUrl
        )
    }
}
