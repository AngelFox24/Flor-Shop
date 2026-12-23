import Foundation

nonisolated enum ErrorDisplayMode: Sendable, Equatable {
//    case inline        // Debajo del campo del formulario
    case alert         // Alerta modal
//    case banner        // Aviso no bloqueante
//    case forceReauth   // Reservado: el manejo real se define más adelante
    case silent        // Solo log
}
