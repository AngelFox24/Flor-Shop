import Foundation
import FlorShopDTOs

@Observable
final class SessionViewModel {
    private let logInUseCase: any LogInUseCase
    private let registerUseCase: any RegisterUseCase
    private let getSubsidiariesUseCase: any GetSubsidiariesUseCase
    private let selectSubsidiaryUseCase: any SelectSubsidiaryUseCase
    private let loadSessionUseCase: any LoadSessionUseCase
    private let logOutUseCase: any LogOutUseCase
    var sessionContainer: SessionContainer?

    init(
        logInUseCase: any LogInUseCase,
        registerUseCase: any RegisterUseCase,
        getSubsidiariesUseCase: any GetSubsidiariesUseCase,
        selectSubsidiaryUseCase: any SelectSubsidiaryUseCase,
        loadSessionUseCase: any LoadSessionUseCase,
        logOutUseCase: any LogOutUseCase
    ) {
        print("[SessionViewModel] Init")
        self.logInUseCase = logInUseCase
        self.registerUseCase = registerUseCase
        self.getSubsidiariesUseCase = getSubsidiariesUseCase
        self.selectSubsidiaryUseCase = selectSubsidiaryUseCase
        self.loadSessionUseCase = loadSessionUseCase
        self.logOutUseCase = logOutUseCase
        AppErrorHandler.shared.register(sessionViewModel: self)
    }

    func login(provider: AuthProvider, token: String) async throws -> [CompanyResponseDTO] {
        let companies = try await logInUseCase.execute(provider: provider, token: token)
        return companies
    }

    func getSubsidiaries(companyCic: String) async throws -> [SubsidiaryResponseDTO] {
        return try await getSubsidiariesUseCase.execute(companyCic: companyCic)
    }

    func logout() async {
        await performLogout()
    }

    /// Ejecuta el cleanup centralizado y devuelve `true` si había una sesión activa.
    @discardableResult
    func handleForcedLogout() async -> Bool {
        let hadActiveSession = sessionContainer != nil
        await performLogout()
        return hadActiveSession
    }

    @discardableResult
    func selectSubsidiary(subsidiaryCic: String) async throws -> SessionConfig {
        let session: SessionConfig = try await selectSubsidiaryUseCase.execute(subsidiaryCic: subsidiaryCic)
        print("[SessionViewModel] Logged in, selectSubsidiary")
        await self.loginOk(session: session)
        return session
    }

    func register(registerStuff: RegisterStuffs) async throws {
        let session = try await registerUseCase.execute(registerStuff: registerStuff)
        print("[SessionViewModel] Logged in, register")
        await self.loginOk(session: session)
    }

    func restoreSession() async {
        guard sessionContainer == nil else { return }
        if let saved = await loadSessionUseCase.execute() {
            print("[SessionViewModel] Logged in, restoreSession")
            await self.loginOk(session: saved)
        }
    }

    private func performLogout() async {
        let container = sessionContainer
        sessionContainer = nil
        if let container {
            do {
                try await container.powerSyncService.disconnect()
            } catch {
                if let appError = ErrorMapper.map(error) {
                    AppLogger.log(appError, context: "SessionViewModel.logout.disconnect")
                }
            }
        }
        await logOutUseCase.execute()
        await TokenManager.shared.clearAll()
    }

    private func loginOk(session: SessionConfig) async {
        print("[SessionViewModel] loginOk")
        guard self.sessionContainer == nil else { return }
        self.sessionContainer = await SessionContainer.create(sessionConfig: session)
    }
}
