import Foundation
import FlorShopDTOs

nonisolated protocol EmployeeRepository: Sendable {
    func save(employee: Employee) async throws
    func invite(email: String, roleCic: String) async throws
    func getEmployees() async throws -> [Employee]
    func getEmployee(employeeCic: String) async throws -> Employee
    func isOwnProfile(employeeCic: String) -> Bool
}

nonisolated final class EmployeeRepositoryImpl: EmployeeRepository {
    let localManager: any LocalEmployeeManager
    let remoteManager: any RemoteEmployeeManager
    init(
        localManager: any LocalEmployeeManager,
        remoteManager: any RemoteEmployeeManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func save(employee: Employee) async throws {
        try await self.remoteManager.save(employee: employee)
    }
    func invite(email: String, roleCic: String) async throws {
        try await self.remoteManager.invite(email: email, roleCic: roleCic)
    }
    func getEmployees() async throws -> [Employee] {
        return try await self.localManager.getEmployees()
    }
    func getEmployee(employeeCic: String) async throws -> Employee {
        return try await self.localManager.getEmployee(employeeCic: employeeCic)
    }
    func isOwnProfile(employeeCic: String) -> Bool {
        return self.localManager.isOwnProfile(employeeCic: employeeCic)
    }
}
