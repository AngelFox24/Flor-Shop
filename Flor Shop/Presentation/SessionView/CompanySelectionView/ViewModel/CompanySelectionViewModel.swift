import Foundation

@MainActor
@Observable
final class CompanySelectionViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
}
