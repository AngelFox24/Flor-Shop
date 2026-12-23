import Foundation

struct OverlayModel: Identifiable, Equatable {
    let id: UUID
    let kind: OverlayCases
    let priority: Int
    let insertionIndex: Int

    static func == (lhs: OverlayModel, rhs: OverlayModel) -> Bool {
        return lhs.id == rhs.id
    }
}
