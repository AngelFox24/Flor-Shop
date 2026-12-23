import Foundation
import FlorShopDTOs

nonisolated protocol GetEmployeesUseCase: Sendable {
    @concurrent func execute(page: Int) async throws -> [Employee]
    @concurrent func inviteEmployee(email: String, roleCic: String) async throws
    @concurrent func getEmployee(employeeCic: String) async throws -> Employee
    func isOwnProfile(employeeCic: String) -> Bool
}

nonisolated final class GetEmployeesUseCaseInteractor: GetEmployeesUseCase {
    private let employeeRepository: any EmployeeRepository
    
    init(employeeRepository: any EmployeeRepository) {
        self.employeeRepository = employeeRepository
    }
    
    @concurrent func execute(page: Int) async throws -> [Employee] {
        return try await self.employeeRepository.getEmployees()
    }
    
    @concurrent func inviteEmployee(email: String, roleCic: String) async throws {
        try await self.employeeRepository.invite(email: email, roleCic: roleCic)
    }
    @concurrent func getEmployee(employeeCic: String) async throws -> Employee {
        try await self.employeeRepository.getEmployee(employeeCic: employeeCic)
    }
    func isOwnProfile(employeeCic: String) -> Bool {
        self.employeeRepository.isOwnProfile(employeeCic: employeeCic)
    }
}
