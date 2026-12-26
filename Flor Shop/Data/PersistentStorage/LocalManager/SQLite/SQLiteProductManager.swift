import Foundation
import PowerSync
import FlorShopDTOs

nonisolated protocol LocalProductManager: Sendable {
    func getProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes, page: Int, pageSize: Int) async throws -> [Product]
    func getProduct(productCic: String) async throws -> Product
    func watchProducts(seachText: String, primaryOrder: PrimaryOrder, filterAttribute: ProductsFilterAttributes)
    throws -> AsyncThrowingStream<[Product], any Error>
}

nonisolated final class SQLiteProductManager: LocalProductManager {
    let sessionConfig: SessionConfig
    let db: any PowerSyncDatabaseProtocol
    init(
        sessionConfig: SessionConfig,
        db: any PowerSyncDatabaseProtocol
    ) {
        self.sessionConfig = sessionConfig
        self.db = db
    }

    func getProducts(
        seachText: String,
        primaryOrder: PrimaryOrder,
        filterAttribute: ProductsFilterAttributes,
        page: Int,
        pageSize: Int
    ) async throws -> [Product] {
        let trimmedText = seachText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")
            .first
            .map(String.init) ?? ""

        var whereClauses: [String] = []
        var parameters: [any Sendable] = []

        if !trimmedText.isEmpty {
            whereClauses.append("p.product_name LIKE ?")
            parameters.append("%\(trimmedText)%")
        }

        whereClauses.append("s.subsidiary_cic = ?")
        parameters.append(sessionConfig.subsidiaryCic)
        whereClauses.append(filterAttribute.whereClause)

        let whereSQL = "WHERE " + whereClauses.joined(separator: " AND ")
        let orderBySQL = primaryOrder.orderBySQL
        let offset = max(page - 1, 0) * pageSize
        let sql = """
            SELECT
                p.id,
                p.product_cic,
                p.product_name,
                p.bar_code,
                p.unit_type,
                p.image_url,
                ps.is_active,
                ps.quantity_stock,
                ps.unit_cost,
                ps.unit_price,
                ps.expiration_date
            FROM products p
            JOIN product_subsidiaries ps
                ON ps.product_id = p.id
            JOIN subsidiaries s
                ON s.id = ps.subsidiary_id
            \(whereSQL)
            \(orderBySQL)
            LIMIT \(pageSize) OFFSET \(offset)
            """

        do {
            return try await db.getAll(
                sql: sql,
                parameters: parameters,
                mapper: { cursor in
                    try Product(
                        id: UUID(uuidString: cursor.getString(name: "id")) ?? UUID(),
                        productCic: cursor.getStringOptional(name: "product_cic"),
                        active: cursor.getBoolean(name: "is_active"),
                        barCode: cursor.getStringOptional(name: "bar_code"),
                        name: cursor.getString(name: "product_name"),
                        qty: cursor.getInt(name: "quantity_stock"),
                        unitType: UnitType(rawValue: cursor.getString(name: "unit_type")) ?? .unit,
                        unitCost: Money(cursor.getInt(name: "unit_cost")),
                        unitPrice: Money(cursor.getInt(name: "unit_price")),
                        expirationDate: cursor.getStringOptional(name: "expiration_date")
                            .flatMap { ISO8601DateFormatter().date(from: $0) },
                        imageUrl: cursor.getStringOptional(name: "image_url")
                    )
                }
            )
        } catch {
            if let appError = ErrorMapper.map(error, function: #function) {
                AppLogger.log(appError, context: "SQLiteProductManager.getProducts")
            }
            return []
        }
    }

    func getProduct(productCic: String) async throws -> Product {
        return try await db.readTransaction { tx in
            try ProductQueries.getProduct(
                productCic: productCic,
                subsidiaryCic: self.sessionConfig.subsidiaryCic,
                tx: tx
            )
        }
    }

    func watchProducts(
        seachText: String,
        primaryOrder: PrimaryOrder,
        filterAttribute: ProductsFilterAttributes
    ) throws -> AsyncThrowingStream<[Product], any Error> {
        let trimmedText = seachText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")
            .first
            .map(String.init) ?? ""

        var whereClauses: [String] = []
        var parameters: [any Sendable] = []

        if !trimmedText.isEmpty {
            whereClauses.append("p.product_name LIKE ?")
            parameters.append("%\(trimmedText)%")
        }

        whereClauses.append("s.subsidiary_cic = ?")
        parameters.append(sessionConfig.subsidiaryCic)
        whereClauses.append(filterAttribute.whereClause)

        let whereSQL = "WHERE " + whereClauses.joined(separator: " AND ")
        let orderBySQL = primaryOrder.orderBySQL
        let sql = """
            SELECT
                p.id,
                p.product_cic,
                p.product_name,
                p.bar_code,
                p.unit_type,
                p.image_url,
                ps.is_active,
                ps.quantity_stock,
                ps.unit_cost,
                ps.unit_price,
                ps.expiration_date
            FROM products p
            JOIN product_subsidiaries ps
                ON ps.product_id = p.id
            JOIN subsidiaries s
                ON s.id = ps.subsidiary_id
            \(whereSQL)
            \(orderBySQL)
            """
        print("[SQLiteProductManager] watchProducts query: \(sql)")
        return try db.watch(
            sql: sql,
            parameters: parameters,
            mapper: { cursor in
                try Product(
                    id: UUID(uuidString: cursor.getString(name: "id")) ?? UUID(),
                    productCic: cursor.getStringOptional(name: "product_cic"),
                    active: cursor.getBoolean(name: "is_active"),
                    barCode: cursor.getStringOptional(name: "bar_code"),
                    name: cursor.getString(name: "product_name"),
                    qty: cursor.getInt(name: "quantity_stock"),
                    unitType: UnitType(rawValue: cursor.getString(name: "unit_type")) ?? .unit,
                    unitCost: Money(cursor.getInt(name: "unit_cost")),
                    unitPrice: Money(cursor.getInt(name: "unit_price")),
                    expirationDate: cursor.getStringOptional(name: "expiration_date")
                        .flatMap { ISO8601DateFormatter().date(from: $0) },
                    imageUrl: cursor.getStringOptional(name: "image_url")
                )
            }
        )
    }
}

nonisolated extension ProductsFilterAttributes {
    var whereClause: String {
        switch self {
        case .allProducts:
            return "ps.is_active = 1 AND ps.quantity_stock > 0"
        case .outOfStock:
            return "ps.quantity_stock <= 0"
        case .productWithdrawn:
            return "ps.is_active = 0"
        }
    }
}

nonisolated extension PrimaryOrder {
    var orderBySQL: String {
        switch self {
        case .nameAsc:
            return "ORDER BY p.product_name ASC"
        case .nameDesc:
            return "ORDER BY p.product_name DESC"
        case .priceAsc:
            return "ORDER BY ps.unit_price ASC"
        case .priceDesc:
            return "ORDER BY ps.unit_price DESC"
        case .quantityAsc:
            return "ORDER BY ps.quantity_stock ASC"
        case .quantityDesc:
            return "ORDER BY ps.quantity_stock DESC"
        }
    }
}
