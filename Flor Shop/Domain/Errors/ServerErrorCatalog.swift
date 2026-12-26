import Foundation
import FlorShopDTOs

nonisolated extension ServerAuthErrorCode {
    var localMessage: String {
        switch self {
        case .baseTokenMissing, .baseTokenExpired, .baseTokenInvalid:
            return "Tu sesión no es válida o ha expirado. Inicia sesión nuevamente."
        case .scopedTokenMissing:
            return "No hay una autorización activa para esta tienda. Vuelve a seleccionarla."
        case .scopedTokenExpired:
            return "Tu autorización para esta tienda expiró."
        case .scopedTokenInvalid:
            return "La autorización para esta tienda no es válida. Vuelve a seleccionar la tienda."
        case .internalServiceTokenMissing,
             .internalServiceTokenExpired,
             .internalServiceTokenInvalid,
             .invalidServiceCredentials:
            return "No se pudo autenticar el servicio. Inténtalo más tarde."
        case .refreshTokenInvalid, .refreshTokenExpired:
            return "Tu sesión ha expirado. Inicia sesión nuevamente."
        case .refreshTokenRevoked:
            return "Tu sesión fue revocada. Inicia sesión nuevamente."
        case .authorizationCodeNotFound,
             .authorizationCodeExpired,
             .authorizationCodeAlreadyExchanged:
            return "El enlace de acceso no es válido o ha expirado. Inicia sesión nuevamente."
        case .exchangeCodeNotFound, .exchangeCodeExpired, .exchangeCodeAlreadyUsed:
            return "El código de registro no es válido o ha expirado. Inicia sesión nuevamente."
        case .exchangeCodeNotExchanged:
            return "El registro aún no está listo para completarse. Vuelve a iniciar el proceso."
        case .unsupportedAuthProvider:
            return "El método de inicio de sesión no está soportado."
        case .invalidGoogleToken:
            return "No se pudo validar tu cuenta de Google. Inicia sesión nuevamente."
        case .userIdentityNotFound:
            return "No encontramos una cuenta asociada. Contacta a soporte o regístrate."
        case .permissionDenied:
            return "No tienes permiso para realizar esta acción."
        case .scopedTokenCompanyMismatch:
            return "Tu autorización no corresponde a esta compañía. Vuelve a seleccionar la tienda."
        case .unknown:
            return "No pudimos completar la operación. Si el problema continúa, contacta a soporte indicando el código de referencia."
        }
    }

    var action: AppErrorAction {
        switch self {
        case .baseTokenMissing,
             .baseTokenExpired,
             .baseTokenInvalid,
             .scopedTokenMissing,
             .scopedTokenExpired,
             .scopedTokenInvalid,
             .refreshTokenInvalid,
             .refreshTokenExpired,
             .refreshTokenRevoked:
            return .logout
        default:
            return .none
        }
    }

    func descriptor(statusCode: Int?) -> ErrorDescriptor {
        ErrorDescriptor(
            title: serverErrorTitle(category: .auth, statusCode: statusCode),
            userMessage: localMessage,
            display: .alert,
            showsCode: true
        )
    }
}

nonisolated extension ServerBusinessErrorCode {
    var localMessage: String {
        switch self {
        case .invalidRequest:
            return "La solicitud no es válida. Revisa los datos enviados."
        case .invalidAmount:
            return "El monto indicado no es válido."
        case .employeeNotFound:
            return "No se encontró el empleado."
        case .employeeNameRequired:
            return "El nombre y apellido son obligatorios."
        case .employeeIdentityAlreadyLinked:
            return "Esta cuenta ya está vinculada a un empleado."
        case .employeeNameAlreadyExists:
            return "Ya existe un empleado con ese nombre y apellido."
        case .employeeSubsidiaryNotFound:
            return "No se encontró la relación del empleado con la tienda."
        case .employeeAlreadyInSubsidiary:
            return "El empleado ya pertenece a esta tienda."
        case .employeeEmailMissing:
            return "La cuenta del empleado no tiene un correo registrado."
        case .employeeLimitReached:
            return "Alcanzaste el límite de empleados de tu plan."
        case .roleNotFound:
            return "No se encontró el rol."
        case .roleNameRequired:
            return "El nombre del rol es obligatorio."
        case .roleOwnerReserved:
            return "El rol de propietario está reservado y no se puede usar aquí."
        case .systemRoleNotEditable:
            return "Los roles del sistema no se pueden editar."
        case .companyNotFound:
            return "No se encontró la compañía."
        case .companyNameAlreadyExists:
            return "Ya existe una compañía con ese nombre."
        case .companyNameRequired:
            return "El nombre de la compañía es obligatorio."
        case .companyRucRequired:
            return "El RUC de la compañía es obligatorio."
        case .subsidiaryNotFound:
            return "No se encontró la tienda."
        case .subsidiaryNameAlreadyExists:
            return "Ya existe una tienda con ese nombre."
        case .subsidiaryNameRequired:
            return "El nombre de la tienda es obligatorio."
        case .subsidiaryUnchanged:
            return "No se realizaron cambios en la tienda."
        case .subsidiaryLimitReached:
            return "Alcanzaste el límite de tiendas de tu plan."
        case .invitationNotFound:
            return "No se encontró la invitación."
        case .invitationNotPending:
            return "La invitación ya no está pendiente."
        case .invitationExpired:
            return "La invitación ha expirado."
        case .invitationEmailMismatch:
            return "Esta invitación pertenece a otro correo electrónico."
        case .invitationAlreadyPending:
            return "Ya existe una invitación pendiente para esta tienda."
        case .invitationAlreadyAccepted:
            return "La invitación ya fue aceptada para esta tienda."
        case .productNotFound:
            return "No se encontró el producto."
        case .productNameRequired:
            return "El nombre del producto es obligatorio."
        case .productNameAlreadyExists:
            return "Ya existe un producto con ese nombre."
        case .productBarcodeAlreadyExists:
            return "Ya existe un producto con ese código de barras."
        case .productSubsidiaryNotFound:
            return "No se encontró el producto en esta tienda."
        case .productLimitReached:
            return "Alcanzaste el límite de productos de tu plan."
        case .customerNotFound:
            return "No se encontró el cliente."
        case .customerNameAlreadyExists:
            return "Ya existe un cliente con ese nombre y apellido."
        case .customerLimitReached:
            return "Alcanzaste el límite de clientes de tu plan."
        case .saleCartEmpty:
            return "La venta no tiene productos."
        case .saleTotalMismatch:
            return "El total de la venta no coincide con el cálculo del sistema."
        case .outOfStock:
            return "No hay stock suficiente para completar la operación."
        case .saleAlreadyExists:
            return "Ya existe una venta con el mismo identificador."
        case .saleDetailAlreadyExists:
            return "Ya existe un detalle de venta con el mismo identificador."
        case .planNotFound:
            return "No se encontró el plan."
        case .planNameAlreadyExists:
            return "Ya existe un plan con ese nombre."
        case .planFeatureInvalid:
            return "La característica del plan no es válida."
        case .planNotAvailable:
            return "El plan no está disponible."
        case .planNotFounder:
            return "El plan seleccionado no es de tipo fundador."
        case .planUpgradeNotAllowed:
            return "No puedes actualizar a un plan superior por esta vía."
        case .planDowngradeNotAllowed:
            return "No puedes cambiar a un plan fundador después de haber tenido un plan de pago."
        case .founderPlanAlreadyUsed:
            return "Ya tienes un plan fundador activo en otra compañía."
        case .subscriptionNotFound:
            return "No se encontró la suscripción."
        case .subscriptionRenewalNotAllowed:
            return "La renovación solo está permitida dentro de los 5 días previos al vencimiento."
        case .paymentNotFound:
            return "No se encontró el pago."
        case .paymentOrderAlreadyExists:
            return "Ya existe una orden de pago para este pago."
        case .paymentOrderMalformed:
            return "La orden de pago no es válida."
        case .paymentDataMismatch:
            return "Los datos del pago no coinciden con la orden."
        case .paymentNotPending:
            return "El pago ya no está pendiente."
        case .paymentAlreadyPaid:
            return "El pago ya fue completado."
        case .appConfigNotFound:
            return "No se encontró la configuración de la aplicación."
        case .unsupportedPlatform:
            return "La plataforma no está soportada."
        case .unknown:
            return "No pudimos completar la operación. Si el problema continúa, contacta a soporte indicando el código de referencia."
        }
    }

    func descriptor(statusCode: Int?) -> ErrorDescriptor {
        ErrorDescriptor(
            title: serverErrorTitle(category: .business, statusCode: statusCode),
            userMessage: localMessage,
            display: .alert,
            showsCode: true
        )
    }
}

nonisolated private func serverErrorTitle(category: ErrorCategory, statusCode: Int?) -> String {
    guard let statusCode else {
        return "No se pudo completar la operación"
    }
    switch statusCode {
    case 400, 422:
        return "Solicitud inválida"
    case 401:
        return category == .auth ? "Sesión no válida" : "Acceso no autorizado"
    case 403:
        return "Acceso denegado"
    case 404:
        return "Recurso no encontrado"
    case 410:
        return "El recurso ya no está disponible"
    case 409:
        return "No se pudo completar la operación"
    default:
        return statusCode >= 500 ? "Error del servicio" : "No se pudo completar la operación"
    }
}
