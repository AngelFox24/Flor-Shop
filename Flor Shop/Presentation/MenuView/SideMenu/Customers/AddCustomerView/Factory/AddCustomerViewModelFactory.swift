import Foundation

struct AddCustomerViewModelFactory {
    static func getAddCustomerViewModel(sessionContainer: SessionContainer) -> AddCustomerViewModel {
        return AddCustomerViewModel(
            saveCustomerUseCase: getSaveCustomerUseCase(sessionContainer: sessionContainer),
            saveImageUseCase: saveImageUseCase(sessionContainer: sessionContainer),
            getCustomersUseCase: getCustomersUseCase(sessionContainer: sessionContainer)
        )
    }
    static private func getSaveCustomerUseCase(sessionContainer: SessionContainer) -> any SaveCustomerUseCase {
        return SaveCustomerInteractor(
            customerRepository: sessionContainer.customerRepository,
            imageRepository: sessionContainer.imageRepository
        )
    }
    static private func saveImageUseCase(sessionContainer: SessionContainer) -> any SaveImageUseCase {
        return SaveImageInteractor(
            imageRepository: sessionContainer.imageRepository
        )
    }
    static private func getCustomersUseCase(sessionContainer: SessionContainer) -> any GetCustomersUseCase {
        return GetCustomersInteractor(
            customerRepository: sessionContainer.customerRepository
        )
    }
}
