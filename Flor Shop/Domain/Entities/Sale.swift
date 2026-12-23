import Foundation
import FlorShopDTOs

nonisolated struct Sale: Identifiable, Sendable {
    let id: UUID
    let paymentType: PaymentType
    let saleDate: Date
    let saleDetail: [SaleDetail]
    let totalSale: Money
}

nonisolated struct SaleRequest: Codable, Sendable {
    let subsidiaryId: UUID
    let updatedSince: String
}
