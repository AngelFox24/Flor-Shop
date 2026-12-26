import SwiftUI

struct MainView: View {
    @Environment(SessionViewModel.self) var session
    init() {
        print("[MainView] Init.")
    }
    var body: some View {
        VStack {
            if let session = session.sessionContainer {
                MainContendView()
                    .environment(session)
            } else {
                WelcomeView()
            }
        }
    }
}

struct MainContendView: View {
    @Environment(\.scenePhase) var scenePhase
    @Environment(OverlayViewModel.self) var overlayViewModel
    @Environment(SessionContainer.self) var sessionContainer
    @Environment(SessionViewModel.self) private var sessionViewModel
    @State private var syncViewModel = SyncViewModel()
    init() {
        print("[MainContendView] Init.")
    }
    var body: some View {
        @Bindable var syncViewModel = syncViewModel
        MenuView()
        .alert(alert: $syncViewModel.alert, alertInfo: syncViewModel.alertInfo)
        .onChange(of: scenePhase) { oldScene, newScene in
            print("[Pow] oldScene: \(oldScene) newScene: \(newScene)")

            switch newScene {
            case .background:
                print("[MainContendView] App en background")
                self.endConection()

            case .active:
                print("[MainContendView] App en uso")
                Task {
                    do {
                        try await sessionContainer.powerSyncService.connect()
                    } catch {
                        await syncViewModel.handle(error)
                    }
                }

            case .inactive:
                print("[MainContendView] App inactive")

            @unknown default:
                break
            }
        }
        .task(id: sessionContainer.session.subsidiaryCic) {
            await syncViewModel.observe(
                powerSyncService: sessionContainer.powerSyncService,
                onLogout: {
                    Task {
                        await sessionViewModel.logout()
                    }
                }
            )
        }
        .task {
            await self.connectPowerSync()
            await self.initialization()
        }
    }
    private func endConection() {
//        Task {
//            do {
//                try await self.sessionContainer.powerSyncService.disconnect()
//            } catch {
//                print("[MainContendView] Error al desconectar a PowerSync: \(error)")
//            }
//        }
    }
    private func initialization() async {
        print("[MainContendView] initialization func")
        let loadingId = self.overlayViewModel.showLoading(origin: "[MainContendView]")
        do {
            if try await !self.sessionContainer.subsidiaryRepository.initialDataExist() {
                try await self.sessionContainer.companyRepository.initialData()
            }
            try await self.sessionContainer.cartRepository.initializeModel()
            try await self.sessionContainer.powerSyncService.waitForFirstSync()
            self.overlayViewModel.endLoading(id: loadingId, origin: "[MainContendView]")
        } catch {
            self.overlayViewModel.endLoading(id: loadingId, origin: "[MainContendView]")
            await syncViewModel.handle(error)
        }
    }
    private func connectPowerSync() async {
        do {
            try await self.sessionContainer.powerSyncService.connect()
        } catch {
            await syncViewModel.handle(error)
        }
    }
    private func connectPowerSyncTask() {
//        let loadingId = self.overlayViewModel.showLoading(origin: "[MainContendView]")
        Task {
            await connectPowerSync()
//            self.overlayViewModel.endLoading(id: loadingId, origin: "[MainContendView]")
            await self.initialization()
        }
    }
}

#Preview {
    @Previewable @State var overlayViewModel = OverlayViewModel()
    MainView()
        .environment(overlayViewModel)
}
