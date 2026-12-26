import Foundation
import SwiftUI
import _PhotosUI_SwiftUI
import FlorShopDTOs
import Kingfisher

@Observable
final class RoleViewModel: AlertPresenting {
    var alert: Bool = false
    var alertInfo: AlertInfo?
    var isLoading: Bool = false
    var availableRoles: [Role] = []
    private let rolesUseCase: any RolesUseCase
    init(
        rolesUseCase: any RolesUseCase
    ) {
        self.rolesUseCase = rolesUseCase
    }
    func loadInitialData() async {
        do {
            let roles = try await self.rolesUseCase.getAllActiveRolesWithoutPermissions()
            self.availableRoles = roles
        } catch {
            await handle(error)
        }
    }
}
