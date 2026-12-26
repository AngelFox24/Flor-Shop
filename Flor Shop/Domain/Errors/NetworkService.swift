import Foundation

/// Identifica el servicio remoto que produjo un error de red.
nonisolated enum NetworkService: String, Sendable, Equatable {
    case api
    case sync
}
