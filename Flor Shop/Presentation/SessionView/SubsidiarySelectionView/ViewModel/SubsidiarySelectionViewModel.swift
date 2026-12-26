import Foundation
import FlorShopDTOs

@Observable
final class SubsidiarySelectionViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var subsidiaries: [SubsidiaryResponseDTO] = []
    func loadInfo(companyCic: String, sessionViewModel: SessionViewModel) async {
        do {
            self.subsidiaries = try await sessionViewModel.getSubsidiaries(companyCic: companyCic)
        } catch {
            await handle(error)
        }
    }
    func selectSubsidiary(subsidiaryCic: String, sessionViewModel: SessionViewModel) {
        Task { [self] in
            do {
                try await sessionViewModel.selectSubsidiary(subsidiaryCic: subsidiaryCic)
            } catch {
                await self.handle(error)
            }
        }
    }
}
