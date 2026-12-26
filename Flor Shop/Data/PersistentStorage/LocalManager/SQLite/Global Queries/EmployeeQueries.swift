import Foundation
import PowerSync
import FlorShopDTOs

nonisolated enum EmployeeQueries {
    static func getEmployeeIdentities(employeeCic: String, tx: any Transaction) throws -> [EmployeeIdentity] {
        let query = """
            SELECT
                ei.provider,
                ei.email
            FROM employee_identities ei
            INNER JOIN employees em
                ON em.id = ei.employee_id
            WHERE em.employee_cic = ?
            LIMIT 1
            """
        let employeeEntities: [EmployeeIdentity] = try tx.getAll(
            sql: query,
            parameters: [
                employeeCic
            ],
            mapper: { cursor in
                guard let provider = try AuthProvider(rawValue: cursor.getString(name: "provider")) else {
                    throw AppError.clientSystem(.localStorageReadFailed, technicalMessage: "Proveedor no coincide con enum")
                }
                return try EmployeeIdentity(
                    id: UUID(),
                    provider: provider,
                    email: cursor.getString(name: "email")
                )
            }
        )
        return employeeEntities
    }
}
