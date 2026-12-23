import Foundation

final class AppContainer {
    static let shared = AppContainer()
    //Local Managers
    private let remoteSessionManager: any RemoteSessionManager
    private let localSessionManager: any LocalSessionManager
    private let localImageFileManager: any LocalImageFileManager
    private let localImageManager: any LocalImageManager
    private let remoteImageManager: any RemoteImageManager
    private let remoteAppConfigManager: any RemoteAppConfigManager
    //Repositories
    let sessionRepository: any SessionRepository
    let imageRepository: any ImageRepository
    let appConfigRepository: any AppConfigRepository
    init() {
        //Repo
        self.remoteSessionManager = RemoteSessionManagerImpl()
        self.localSessionManager = LocalSessionManagerImpl()
        self.sessionRepository = SessionRepositoryImpl(
            remoteManager: remoteSessionManager,
            localManager: localSessionManager
        )
        self.localImageFileManager = LocalImageFileManagerImpl()
        self.localImageManager = LocalImageManagerImpl(fileManager: localImageFileManager)
        self.remoteImageManager = RemoteImageManagerImpl()
        self.remoteAppConfigManager = RemoteAppConfigManagerImpl()
        self.imageRepository = ImageRepositoryImpl(
            localManager: localImageManager,
            remoteManager: remoteImageManager
        )
        self.appConfigRepository = AppConfigRepositoryImpl(remoteManager: remoteAppConfigManager)
    }
}
