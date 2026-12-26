import Foundation
import PowerSync
import FlorShopDTOs

nonisolated enum CartQueries {
    private struct CartRow {
        let id: UUID
        let cartId: String
        let customerCic: String?
    }
    static func getCart(employeeCic: String, subsidiaryCic: String, tx: any Transaction) throws -> Car {
        print("[CartQueries] getCart: employeeCic: \(employeeCic), subsidiaryCic: \(subsidiaryCic)")
        let sql = """
                SELECT c.id, c.customer_cic
                FROM cart c
                WHERE c.employee_cic = ? AND c.subsidiary_cic = ?
                LIMIT 1
                """
        let cartRow = try tx.get(
            sql: sql,
            parameters: [employeeCic, subsidiaryCic],
            mapper: { cursor in
                let cartId = try cursor.getString(name: "id")
                guard let uuid = UUID(uuidString: cartId) else {
                    throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "InvalidCartId: \(cartId)")
                }
                return CartRow(
                    id: uuid,
                    cartId: cartId,
                    customerCic: try cursor.getStringOptional(name: "customer_cic")
                )
            }
        )
        let details = try CartDetailQueries.getCartDetails(
            cartId: cartRow.cartId,
            subsidiaryCic: subsidiaryCic,
            tx: tx
        )
        return Car(
            id: cartRow.id,
            cartDetails: details,
            customerCic: cartRow.customerCic
        )
    }
    static func getCart2(employeeCic: String, subsidiaryCic: String, tx: any Transaction) throws -> Car {
        print("[CartQueries] getCart2: employeeCic: \(employeeCic), subsidiaryCic: \(subsidiaryCic)")
        let checkCartSQL = """
            SELECT c.id, c.customer_cic
            FROM cart c
            WHERE c.employee_cic = ? AND c.subsidiary_cic = ?
            LIMIT 1
            """
        
        return try tx.get(
            sql: checkCartSQL,
            parameters: [employeeCic, subsidiaryCic],
            mapper: { cursor in
                let cartId = try cursor.getString(name: "id")
                guard let uuid = UUID(uuidString: cartId) else {
                    throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "InvalidCartId: \(cartId)")
                }
                return try Car(
                    id: uuid,
                    cartDetails: CartDetailQueries.getCartDetails(cartId: cartId, subsidiaryCic: subsidiaryCic, tx: tx),
                    customerCic: cursor.getStringOptional(name: "customer_cic")
                )
            }
        )
    }
    static func getCartQuantity(cartId: String, tx: any Transaction) throws -> Int {
        let sql = """
          SELECT COUNT(*) AS total_items
          FROM cart_detail
          WHERE cart_id = ?
          """
        
        return try tx.get(
            sql: sql,
            parameters: [cartId],
            mapper: { cursor in
                try cursor.getInt(name: "total_items")
            }
        )
    }
}
