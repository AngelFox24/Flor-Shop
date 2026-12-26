import Foundation
import PowerSync
import FlorShopDTOs

nonisolated protocol LocalEmployeeManager: Sendable {
    func getEmployees() async throws -> [Employee]
    func getEmployee(employeeCic: String) async throws -> Employee
    func isOwnProfile(employeeCic: String) -> Bool
}

nonisolated final class SQLiteEmployeeManager: LocalEmployeeManager {
    let sessionConfig: SessionConfig
    let db: any PowerSyncDatabaseProtocol
    init(
        sessionConfig: SessionConfig,
        db: any PowerSyncDatabaseProtocol
    ) {
        self.sessionConfig = sessionConfig
        self.db = db
    }
    func getEmployees() async throws -> [Employee] {
        return try await self.db.readTransaction { tx in
            print("[SQLiteLocalEmployeeManager] get employees")
            
            let sql = """
                    SELECT
                       e.employee_cic,
                       e.name,
                       e.last_name,
                       e.phone_number,
                       e.image_url,
                       es.is_active,
                       rl.role_cic,
                       rl.role_name,
                       rl.is_active,
                       rl.is_system_role
                    FROM employees e
                    INNER JOIN employee_subsidiaries es
                        ON es.employee_id = e.id
                    INNER JOIN roles rl
                        ON rl.id = es.role_id
                    ORDER BY e.name ASC
                """
            
            let employeeRows: [EmployeeRow] = try tx.getAll(
                sql: sql,
                parameters: [],
                mapper: { cursor in
                    let role = try Role(
                        id: UUID(),
                        roleCic: cursor.getString(name: "role_cic"),
                        roleName: cursor.getString(name: "role_name"),
                        isActive: cursor.getBoolean(name: "is_active"),
                        isSystemRole: cursor.getBoolean(name: "is_system_role"),
                        permissions: []
                    )
                    return try EmployeeRow(
                        employeeCic: cursor.getString(name: "employee_cic"),
                        name: cursor.getString(name: "name"),
                        lastName: cursor.getString(name: "last_name"),
                        role: role,
                        imageUrl: cursor.getStringOptional(name: "image_url"),
                        isActive: cursor.getBoolean(name: "is_active"),
                        phoneNumber: cursor.getStringOptional(name: "phone_number")
                    )
                }
            )
            var employees: [Employee] = []
            for employeeRow in employeeRows {
                let employeeEntities: [EmployeeIdentity] = try EmployeeQueries.getEmployeeIdentities(employeeCic: employeeRow.employeeCic, tx: tx)
                employees.append(
                    Employee(
                        id: UUID(),
                        employeeCic: employeeRow.employeeCic,
                        isOwnProfile: employeeRow.employeeCic == self.sessionConfig.employeeCic,
                        name: employeeRow.name,
                        lastName: employeeRow.lastName,
                        identities: employeeEntities,
                        role: employeeRow.role,
                        imageUrl: employeeRow.imageUrl,
                        active: employeeRow.isActive,
                        phoneNumber: employeeRow.phoneNumber
                    )
                )
            }
            return employees
        }
    }
    
    func getEmployee(employeeCic: String) async throws -> Employee {
        return try await self.db.readTransaction { tx in
            let sql = """
                SELECT
                    e.employee_cic,
                    e.name,
                    e.last_name,
                    e.phone_number,
                    e.image_url,
                    es.is_active,
                    rl.role_cic,
                    rl.role_name,
                    rl.is_active,
                    rl.is_system_role
                FROM employees e
                INNER JOIN employee_subsidiaries es
                    ON es.employee_id = e.id
                INNER JOIN subsidiaries s
                    ON s.id = es.subsidiary_id
                INNER JOIN roles rl
                    ON rl.id = es.role_id
                WHERE e.employee_cic = ?
                  AND s.subsidiary_cic = ?
                LIMIT 1
                """
            let employeeRow: EmployeeRow? = try tx.getOptional(
                sql: sql,
                parameters: [
                    employeeCic,
                    self.sessionConfig.subsidiaryCic
                ],
                mapper: { cursor in
                    let role = try Role(
                        id: UUID(),
                        roleCic: cursor.getString(name: "role_cic"),
                        roleName: cursor.getString(name: "role_name"),
                        isActive: cursor.getBoolean(name: "is_active"),
                        isSystemRole: cursor.getBoolean(name: "is_system_role"),
                        permissions: []
                    )
                    return try EmployeeRow(
                        employeeCic: cursor.getString(name: "employee_cic"),
                        name: cursor.getString(name: "name"),
                        lastName: cursor.getString(name: "last_name"),
                        role: role,
                        imageUrl: cursor.getStringOptional(name: "image_url"),
                        isActive: cursor.getBoolean(name: "is_active"),
                        phoneNumber: cursor.getStringOptional(name: "phone_number")
                    )
                }
            )
            guard let employeeR = employeeRow else {
                throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "Empleado no encontrado")
            }
            let employeeEntities: [EmployeeIdentity] = try EmployeeQueries.getEmployeeIdentities(employeeCic: employeeCic, tx: tx)
            return Employee(
                id: UUID(),
                employeeCic: employeeR.employeeCic,
                isOwnProfile: employeeR.employeeCic == self.sessionConfig.employeeCic,
                name: employeeR.name,
                lastName: employeeR.lastName,
                identities: employeeEntities,
                role: employeeR.role,
                imageUrl: employeeR.imageUrl,
                active: employeeR.isActive,
                phoneNumber: employeeR.phoneNumber
            )
        }
    }
    func isOwnProfile(employeeCic: String) -> Bool {
        self.sessionConfig.employeeCic == employeeCic
    }
}

nonisolated struct EmployeeRow: Sendable {
    let employeeCic: String
    let name: String
    let lastName: String
    let role: Role
    let imageUrl: String?
    let isActive: Bool
    let phoneNumber: String?
}
