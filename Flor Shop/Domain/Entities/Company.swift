import Foundation
import FlorShopDTOs

nonisolated struct Company: Identifiable, Sendable {
    var id: UUID
    var companyCic: String?
    var companyName: String
    var ruc: String
}

nonisolated extension Company {
    func toCompanyDTO() -> CompanyServerDTO {
        return CompanyServerDTO(
            companyName: companyName,
            ruc: ruc
        )
    }
}
