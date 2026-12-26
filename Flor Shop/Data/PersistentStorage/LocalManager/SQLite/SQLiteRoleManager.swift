import Foundation
import PowerSync
import FlorShopDTOs

nonisolated protocol LocalRoleManager: Sendable {
    func getAllActiveRolesWithoutPermissions() async throws -> [Role]
    func getRole(roleCic: String) async throws -> Role
    func getAllPermission() async throws -> [Permissions]
}

nonisolated final class SQLiteRoleManager: LocalRoleManager {
    let sessionConfig: SessionConfig
    let db: any PowerSyncDatabaseProtocol
    init(
        sessionConfig: SessionConfig,
        db: any PowerSyncDatabaseProtocol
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
    
    func getRole(roleCic: String) async throws -> Role {
        return try await db.readTransaction { tx in
            let sql = """
                SELECT ro.role_cic,
                       ro.role_name,
                       ro.is_system_role,
                       ro.is_active
                FROM roles ro
                JOIN subsidiaries sb ON sb.id = ro.subsidiary_id
                WHERE sb.subsidiary_cic = ? AND ro.role_cic = ?
                """
            let permissions = try self.getPermission(roleCic: roleCic, tx: tx)
            let role = try tx.getOptional(
                sql: sql,
                parameters: [self.sessionConfig.subsidiaryCic, roleCic],
                mapper: { cursor in
                    try Role(
                        id: UUID(),
                        roleCic: cursor.getString(name: "role_cic"),
                        roleName: cursor.getString(name: "role_name"),
                        isActive: cursor.getBoolean(name: "is_active"),
                        isSystemRole: cursor.getBoolean(name: "is_system_role"),
                        permissions: permissions
                    )
                }
            )
            guard let role else {
                throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "No se encontro el rol")
            }
            return role
        }
    }
    func getAllPermission() async throws -> [Permissions] {
        let sql = """
            SELECT DISTINCT p.name,
                            p.key
            FROM permissions p
            """
        return try await db.getAll(
            sql: sql,
            parameters: [],
            mapper: { cursor in
                guard let key = try PermissionKey(rawValue: cursor.getString(name: "key")) else {
                    throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "El key de los permisos no coincide")
                }
                return try Permissions(
                    id: UUID(),
                    name: cursor.getString(name: "name"),
                    key: key
                )
            }
        )
    }
    private func getPermission(roleCic: String, tx: any Transaction) throws -> [Permissions] {
        let sql = """
            SELECT p.name,
                   p.key
            FROM role_permissions rp
            JOIN permissions p ON p.id = rp.permission_id
            JOIN roles ro ON ro.id = rp.role_id
            JOIN subsidiaries sb ON sb.id = ro.subsidiary_id
            WHERE sb.subsidiary_cic = ? AND ro.role_cic = ?
            """
        return try tx.getAll(
            sql: sql,
            parameters: [self.sessionConfig.subsidiaryCic, roleCic],
            mapper: { cursor in
                guard let key = try PermissionKey(rawValue: cursor.getString(name: "key")) else {
                    throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "El key de los permisos no coincide")
                }
                return try Permissions(
                    id: UUID(),
                    name: cursor.getString(name: "name"),
                    key: key
                )
            }
        )
    }
}
