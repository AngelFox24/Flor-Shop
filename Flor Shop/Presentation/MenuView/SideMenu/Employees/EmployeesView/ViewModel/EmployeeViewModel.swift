import Foundation

@Observable
final class EmployeeViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var employeeList: [Employee] = []
    var searchText: String = ""
    private let getEmployeesUseCase: any GetEmployeesUseCase
    init(getEmployeesUseCase: any GetEmployeesUseCase) {
        self.getEmployeesUseCase = getEmployeesUseCase
    }
    // MARK: CRUD Core Data
    func fetchListEmployees() async throws {
        self.employeeList = try await self.getEmployeesUseCase.execute(page: 1)
    }
}
