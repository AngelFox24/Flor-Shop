import Foundation

@MainActor
struct RegistrationViewModelFactory {
    static func getViewModel() -> RegistrationViewModel {
        return RegistrationViewModel()
    }
}
