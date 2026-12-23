import Foundation

@Observable
nonisolated final class SessionContainer: Sendable {
    //Session Config
    let session: SessionConfig
    //Services
    private let fileManager: any LocalImageFileManager
    //Local Managers
    private let localImageManager: LocalImageManagerImpl
    private let sqlLiteSubsidiaryManager: SQLiteSubsidiaryManager
    private let sqlLiteEmployeeManager: SQLiteEmployeeManager
    private let sqlLiteCustomerManager: any LocalCustomerManager
    private let sqlLiteProductManager: any LocalProductManager
    private let sqlLiteCartManager: any LocalCartManager
    private let sqlLiteSaleManager: any LocalSaleManager
    private let sqlLiteRoleManager: any LocalRoleManager
    //Remote Managers
    private let remoteImageManager: RemoteImageManagerImpl
    private let remoteProductManager: RemoteProductManagerImpl
    private let remoteSaleManager: RemoteSaleManagerImpl
    private let remoteCompanyManager: RemoteCompanyManagerImpl
    private let remoteSubsidiaryManager: RemoteSubsidiaryManagerImpl
    private let remoteEmployeeManager: RemoteEmployeeManagerImpl
    private let remoteCustomerManager: RemoteCustomerManagerImpl
    private let remoteRoleManager: RemoteRoleManagerImpl
    //Repositories
    let companyRepository: any CompanyRepository
    let subsidiaryRepository: any SubsidiaryRepository
    let employeeRepository: any EmployeeRepository
    let customerRepository: any CustomerRepository
    let productRepository: any ProductRepository
    let cartRepository: any CarRepository
    let salesRepository: any SaleRepository
    let imageRepository: any ImageRepository
    let roleRepository: any RoleRepository
    let powerSyncService: PowerSyncService
    init(sessionConfig: SessionConfig) {
        self.session = sessionConfig
        self.powerSyncService = PowerSyncService(sessionConfig: sessionConfig)
        //MARK: Helpers
        self.fileManager = LocalImageFileManagerImpl()
        //MARK: Local Managers
        self.localImageManager = LocalImageManagerImpl(fileManager: self.fileManager)
        self.sqlLiteSubsidiaryManager = SQLiteSubsidiaryManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteEmployeeManager = SQLiteEmployeeManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteCustomerManager = SQLiteCustomerManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteProductManager = SQLiteProductManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteCartManager = SQLiteCartManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteSaleManager = SQLiteSaleManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        self.sqlLiteRoleManager = SQLiteRoleManager(sessionConfig: sessionConfig, db: powerSyncService.db)
        //MARK: Remote Managers
        self.remoteImageManager = RemoteImageManagerImpl()
        self.remoteProductManager = RemoteProductManagerImpl(sessionConfig: sessionConfig)
        self.remoteSaleManager = RemoteSaleManagerImpl(sessionConfig: sessionConfig)
        self.remoteCompanyManager = RemoteCompanyManagerImpl(sessionConfig: sessionConfig)
        self.remoteSubsidiaryManager = RemoteSubsidiaryManagerImpl(sessionConfig: sessionConfig)
        self.remoteEmployeeManager = RemoteEmployeeManagerImpl(sessionConfig: sessionConfig)
        self.remoteCustomerManager = RemoteCustomerManagerImpl(sessionConfig: sessionConfig)
        self.remoteRoleManager = RemoteRoleManagerImpl(sessionConfig: sessionConfig)
        //MARK: Repositorios
        self.companyRepository = CompanyRepositoryImpl(remoteManager: remoteCompanyManager)
        self.subsidiaryRepository = SubsidiaryRepositoryImpl(localManager: sqlLiteSubsidiaryManager, remoteManager: remoteSubsidiaryManager)
        self.employeeRepository = EmployeeRepositoryImpl(localManager: sqlLiteEmployeeManager, remoteManager: remoteEmployeeManager)
        self.customerRepository = CustomerRepositoryImpl(localManager: sqlLiteCustomerManager, remoteManager: remoteCustomerManager)
        self.productRepository = ProductRepositoryImpl(localManager: sqlLiteProductManager, remoteManager: remoteProductManager)
        self.cartRepository = CarRepositoryImpl(localManager: sqlLiteCartManager)
        self.salesRepository = SaleRepositoryImpl(localManager: sqlLiteSaleManager, remoteManager: remoteSaleManager, localCartManager: sqlLiteCartManager)
        self.imageRepository = ImageRepositoryImpl(localManager: localImageManager, remoteManager: remoteImageManager)
        self.roleRepository = RoleRepositoryImpl(localManager: sqlLiteRoleManager, remoteManager: remoteRoleManager)
    }
}

extension SessionContainer {
    /// Crea el contenedor fuera del actor principal, en el pool cooperativo.
    /// Los managers y repositorios son `Sendable`, por lo que el resultado
    /// puede enviarse de vuelta al `MainActor` sin problemas.
    @concurrent
    static func create(sessionConfig: SessionConfig) async -> SessionContainer {
        SessionContainer(sessionConfig: sessionConfig)
    }

    static var preview: SessionContainer {
        SessionContainer(
            sessionConfig: SessionConfig(
                companyCic: UUID().uuidString,
                subsidiaryCic: UUID().uuidString,
                employeeCic: UUID().uuidString
            )
        )
    }
}
