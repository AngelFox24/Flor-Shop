import Foundation
import PowerSync
import FlorShopDTOs

protocol LocalRoleManager {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
}

final class SQLiteRoleManager: LocalRoleManager {
    let sessionConfig: SessionConfig
    let db: PowerSyncDatabaseProtocol
    init(
        sessionConfig: SessionConfig,
        db: PowerSyncDatabaseProtocol
    ) {
        self.sessionConfig = sessionConfig
        self.db = db
    }

    func getAllActiveRolesWithoutPermissions() async throws -> [Role] {
        let sql = """
            SELECT ro.role_cic,
                   ro.role_name,
                   ro.is_system_role,
                   ro.is_active
            FROM roles ro
            JOIN subsidiaries sb ON sb.id = ro.subsidiary_id
            WHERE sb.subsidiary_cic = ?
            """
        return try await db.getAll(
            sql: sql,
            parameters: [self.sessionConfig.subsidiaryCic],
            mapper: { cursor in
                try Role(
                    id: UUID(),
                    roleCic: cursor.getString(name: "role_cic"),
                    roleName: cursor.getString(name: "role_name"),
                    isActive: cursor.getBoolean(name: "is_active"),
                    isSystemRole: cursor.getBoolean(name: "is_system_role"),
                    permissions: []
                )
            }
        )
    }
}
