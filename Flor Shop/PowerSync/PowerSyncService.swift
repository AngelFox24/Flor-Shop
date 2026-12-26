import Foundation
import PowerSync

nonisolated enum PowerSyncEvent: Sendable, Equatable {
    case connected
    case failed(AppError)
}

nonisolated enum PowerSyncErrorMapper {
    static func map(_ error: any Error) -> AppError? {
        if let appError = error as? AppError {
            return appError
        }
        if let powerSyncError = error as? PowerSyncError {
            return mapPowerSyncError(powerSyncError)
        }
        return ErrorMapper.map(error, networkService: .sync)
    }

    private static func mapPowerSyncError(_ error: PowerSyncError) -> AppError? {
        switch error {
        case .operationFailed(let message, let underlyingError):
            if let underlyingError {
                return map(underlyingError)
            }
            if let message, message.contains("status code 401") {
                return .clientAuth(
                    .sessionMissing,
                    technicalMessage: "PowerSync HTTP 401: \(message)",
                    statusCode: 401
                )
            }
            return .clientSystem(
                .internalError,
                userMessage: "La sincronización ha fallado. Espera mientras se reintenta automáticamente.",
                technicalMessage: "PowerSyncError.operationFailed: \(message ?? "nil")"
            )
        case .sqliteError(let extendedResultCode, let offset, let message, let errorString, let sql):
            return .clientSystem(
                .internalError,
                userMessage: "La sincronización ha fallado. Espera mientras se reintenta automáticamente.",
                technicalMessage: "PowerSyncError.sqliteError code=\(extendedResultCode) offset=\(String(describing: offset)) message=\(message ?? "nil") errorString=\(errorString ?? "nil") sql=\(sql ?? "nil")"
            )
        }
    }
}

actor PowerSyncService {
    enum State {
        case disconnected
        case connecting
        case connected
        case disconnecting
    }

    private var state: State = .disconnected
    private(set) var connectCount = 0
    private(set) var disconnectCount = 0
    private let instanceId = UUID()
    
    let db: any PowerSyncDatabaseProtocol
    let schema = FlorShopCoreSchema
    let connector: any PowerSyncBackendConnectorProtocol

    init(sessionConfig: SessionConfig) {
        print("[PowerSyncService] Initializing \(instanceId)")
        self.db = PowerSyncDatabase(
            schema: schema,
            dbFilename: "florshopcore.sqlite",
            logger: DefaultLogger(minSeverity: .debug)
        )
        self.connector = PostgresConnector(sessionConfig: sessionConfig)
    }

    func connect() async throws {
        guard state == .disconnected else {
            print("[PowerSyncService] Connect ignored. Current state: \(state)")
            return
        }

        connectCount += 1
        print("[PowerSyncService \(instanceId)] Connect request #\(connectCount)")

        state = .connecting

        do {
            print("[PowerSyncService] Connecting to database...")
            try await db.connect(connector: connector, options: nil)
            state = .connected
            print("[PowerSyncService] End of Connecting.")
        } catch {
            state = .disconnected
            throw error
        }
    }

    func disconnect() async throws {
        guard state == .connected else {
            print("[PowerSyncService] Disconnect ignored. Current state: \(state)")
            return
        }

        disconnectCount += 1
        print("[PowerSyncService] Disconnect request #\(disconnectCount)")

        state = .disconnecting

        do {
            print("[PowerSyncService] Disconnecting from database...")
            try await db.disconnect()
            state = .disconnected
            print("[PowerSyncService] End of disconnection from database...")
        } catch {
            state = .connected
            throw error
        }
    }

    func waitForFirstSync() async throws {
        print("[PowerSyncService] Waiting for first sync...")
        try await db.waitForFirstSync()
        print("[PowerSyncService] End of first sync.")
    }

    /// Emite el estado relevante para la UI: `failed` cuando PowerSync reporta un error
    /// de descarga/subida y `connected` cuando vuelve a estar sano.
    func observeEvents() -> AsyncStream<PowerSyncEvent> {
        let statusFlow = db.currentStatus.asFlow()
        return AsyncStream { continuation in
            let task = Task {
                var lastEvent: PowerSyncEvent?
                for await status in statusFlow {
                    if Task.isCancelled { break }
                    guard let event = Self.makeEvent(from: status), event != lastEvent else { continue }
                    lastEvent = event
                    continuation.yield(event)
                }
                continuation.finish()
            }
            continuation.onTermination = { @Sendable _ in
                task.cancel()
            }
        }
    }

    private nonisolated static func makeEvent(from status: any SyncStatusData) -> PowerSyncEvent? {
        if let rawError = status.anyError, let error = rawError as? any Error {
            guard let appError = PowerSyncErrorMapper.map(error) else { return nil }
            return .failed(appError)
        }
        if status.connected {
            return .connected
        }
        return nil
    }
}
