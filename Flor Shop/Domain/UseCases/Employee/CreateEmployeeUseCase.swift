import Foundation

nonisolated protocol CreateEmployeeUseCase: Sendable {
    @concurrent func execute(employee: Employee) async throws
}

nonisolated final class CreateEmployeeInteractor: CreateEmployeeUseCase {
    private let employeeRepository: any EmployeeRepository
    
    init(
        employeeRepository: any EmployeeRepository
    ) {
        self.employeeRepository = employeeRepository
    }
    
    @concurrent func execute(employee: Employee) async throws {
        try await self.employeeRepository.save(employee: employee)
    }
}
