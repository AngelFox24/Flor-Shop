import Foundation

@MainActor
struct SubsidiarySelectionViewModelFactory {
    static func getViewModel() -> SubsidiarySelectionViewModel {
        return SubsidiarySelectionViewModel()
    }
}
