import Foundation

@MainActor
struct CompanySelectionViewModelFactory {
    static func getViewModel() -> CompanySelectionViewModel {
        return CompanySelectionViewModel()
    }
}
