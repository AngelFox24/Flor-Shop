import Foundation
import FlorShopDTOs

protocol EmployeeRepository {
    func save(employee: Employee) async throws
    func invite(email: String, roleCic: String) async throws
    func getEmployees() async throws -> [Employee]
    func getEmployee(employeeCic: String) async throws -> Employee
    func isOwnProfile(employeeCic: String) -> Bool
}

class EmployeeRepositoryImpl: EmployeeRepository {
    let localManager: LocalEmployeeManager
    let remoteManager: RemoteEmployeeManager
    let cloudBD = true
    init(
        localManager: LocalEmployeeManager,
        remoteManager: RemoteEmployeeManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    func save(employee: Employee) async throws {
        if cloudBD {
            try await self.remoteManager.save(employee: employee)
        }
    }
    func invite(email: String, roleCic: String) async throws {
        if cloudBD {
            try await self.remoteManager.invite(email: email, roleCic: roleCic)
        }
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
