import Foundation
import FlorShopDTOs

nonisolated struct Subsidiary: Identifiable, Sendable {
    var id: UUID
    let subsidiaryCic: String?
    var name: String
    var imageUrl: String?
}

nonisolated extension Subsidiary {
    func toSubsidiaryDTO() -> SubsidiaryServerDTO {
        return SubsidiaryServerDTO(
            subsidiaryCic: subsidiaryCic,
            name: name,
            imageUrl: imageUrl,
        )
    }
}
