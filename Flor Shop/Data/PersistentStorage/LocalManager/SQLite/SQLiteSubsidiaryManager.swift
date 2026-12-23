import Foundation
import PowerSync
import FlorShopDTOs

nonisolated protocol LocalSubsidiaryManager: Sendable {
    func initialDataExist() async throws -> Bool
}

nonisolated final class SQLiteSubsidiaryManager: LocalSubsidiaryManager {
    let sessionConfig: SessionConfig
    let db: any PowerSyncDatabaseProtocol
    init(
        sessionConfig: SessionConfig,
        db: any PowerSyncDatabaseProtocol
    ) {
        self.sessionConfig = sessionConfig
        self.db = db
    }
    func initialDataExist() async throws -> Bool {
        let companyExists = try await companyExists()
        let subsidiaryExists = try await subsidiaryExists()
        return companyExists && subsidiaryExists
    }

    private func companyExists() async throws -> Bool {
        let sql = """
            SELECT 1
            FROM companies
            WHERE company_cic = ?
            LIMIT 1
            """
        
        let results: [Int] = try await db.getAll(
            sql: sql,
            parameters: [sessionConfig.companyCic],
            mapper: { cursor in
                try cursor.getInt(index: 0)
            }
        )
        
        return !results.isEmpty
    }
    
    private func subsidiaryExists() async throws -> Bool {
        let sql = """
            SELECT 1
            FROM subsidiaries sb
            INNER JOIN companies cp
                ON cp.id = sb.company_id
            WHERE sb.subsidiary_cic = ?
              AND cp.company_cic = ?
            LIMIT 1
            """
        
        let results: [Int] = try await db.getAll(
            sql: sql,
            parameters: [
                sessionConfig.subsidiaryCic,
                sessionConfig.companyCic
            ],
            mapper: { cursor in
                try cursor.getInt(index: 0)
            }
        )
        
        return !results.isEmpty
    }
}
