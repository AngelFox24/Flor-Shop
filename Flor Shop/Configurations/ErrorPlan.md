# Plan de manejo de errores

Objetivo: un solo modelo de errores tipados para todos los servicios Vapor, `FlorShopWeb` e iOS. El contrato de tipos y códigos vive en `florshop-dtos`; cada backend lo traduce a HTTP con status centralizado y un sobre JSON estable; los clientes decodifican ese sobre y lo convierten a su propia capa de presentación.

El plan se ejecuta por etapas, en este orden:

1. Contrato y catálogo de códigos en `florshop-dtos`.
2. Librerías `florshop-auth-client` y `florshop-networking`.
3. `FlorShopCore`: middleware propio y reescritura total de todos los errores actuales.
4. Resto de backends Vapor: no aplica (ver Etapa 4).
5. `FlorShopWeb`.
6. iOS.
7. Versionado, publicación y actualización de pins (al final, cuando las librerías estén estables).

Decisiones transversales:

- No se escriben tests.
- Todos los servicios backend y frontend usan el nuevo modelo. No hace falta compatibilidad con `ErrorMiddleware.default` ni con el formato anterior `{"error": true, "reason": ...}`.
- No se crea una librería nueva de errores: `florshop-dtos` sigue siendo el contrato compartido.
- La migración de errores en cada backend es total en su etapa, no gradual.

## Reglas base

- Código visible: `S` (servidor) o `C` (cliente) + categoría + código numérico de 3 dígitos: `[S-AE-001]`, `[C-NE-002]`.
- `ErrorOrigin`: `server = "S"`, `client = "C"`.
- `ErrorCategory` (sin casos nuevos): `business = "BE"`, `network = "NE"`, `auth = "AE"`, `system = "SE"`.
- El servidor solo emite tipos `"AE"` y `"BE"` (rawValue de `ErrorCategory`). No existen `validation` ni `permission`.
- `NE` es solo de cliente. Errores de cliente (red, decoding, almacenamiento local) nunca se envían por la API.
- Los códigos numéricos son inmutables y solo crecen: nunca se renumera ni se reutiliza un código.
- `999` queda reservado como fallback de decodificación/cliente. El backend nunca lo emite: solo lanza códigos conocidos.
- La identidad de un error es `type` + `code`, nunca el texto de `message`.
- El status HTTP se decide en un solo lugar del backend por código (tabla de la Etapa 1 implementada en `FlorShopCore`); quien lanza el error no elige status.
- `APIError` no lleva `requestId`. El backend usa `req.id` de Vapor (toma `X-Request-Id` si viene o genera un UUID y lo agrega al metadata del logger) y el middleware lo incluye en el sobre y en el header `X-Request-Id` de la respuesta (idealmente en todas las respuestas, no solo en errores).
- Al usuario se le muestra el descriptor local del cliente. En logs se guarda el `message` técnico del backend y el `requestId` (además de tipo/código crudos si no se pudieron mapear).
- Los enums de errores que hoy existen en iOS y Web son prototipos/ejemplos no cerrados: sus números actuales no son contrato y no hay que congelarlos.

## Etapa 1 — Contrato y códigos en `florshop-dtos`

Target `FlorShopDTOs` (carpeta `Sources/FlorShop_SharedDTOs/`). Crear una carpeta `Shared DTOs/Errors/` con:

- `ErrorOrigin.swift`
- `ErrorCategory.swift`
- `APIErrorResponse.swift`
- `ServerAuthErrorCode.swift`
- `ServerBusinessErrorCode.swift`
- `ServerError.swift`

### Tipos base

```swift
public enum ErrorOrigin: String, Codable, Sendable, CaseIterable {
    case server = "S"
    case client = "C"
}

public enum ErrorCategory: String, Codable, Sendable, CaseIterable {
    case business = "BE"
    case network = "NE"
    case auth = "AE"
    case system = "SE"
}
```

```swift
public struct APIErrorResponse: Codable, Sendable, Equatable {
    public let type: String      // "AE" | "BE" (primitivo, no enum cerrado)
    public let code: Int         // primitivo, no enum cerrado
    public let message: String?  // técnico, para logs
    public let requestId: String?

    public init(
        type: String,
        code: Int,
        message: String? = nil,
        requestId: String? = nil
    ) {
        self.type = type
        self.code = code
        self.message = message
        self.requestId = requestId
    }
}
```

El `init` público es obligatorio: `FlorShopCore` construye el sobre, `ServerError` necesita `Equatable` y los clientes lo decodifican.

### Enums de códigos del servidor

Ambos son `Int`, `Sendable`, `Equatable`, `Hashable`, `CaseIterable`, con `unknown = 999` reservado y `init(rawCode:)` que mapea cualquier valor no conocido a `.unknown`:

```swift
public init(rawCode: Int) {
    self = Self(rawValue: rawCode) ?? .unknown
}
```

Además, `ServerAuthErrorCode` conforma `Error` (`public enum ServerAuthErrorCode: Int, Error, Sendable, ...`) para que `florshop-auth-client` pueda lanzar directamente sus casos de token (1–9) sin definir un enum de errores propio.

Reglas de uso:

- El backend nunca construye `.unknown`; solo lanza códigos conocidos.
- Si a `florshop-auth-client` le falta un caso de error de token, se agrega un nuevo caso al final de `ServerAuthErrorCode` (sin renumerar ni reutilizar códigos) y se añade a la tabla de status.
- `asServerError()` nunca devuelve `.auth(.unknown)` ni `.business(.unknown)`: un `999` o un código no reconocido se resuelve como `.unknown(APIErrorResponse)` conservando los primitivos.

#### `ServerAuthErrorCode` (tipo `AE`)

| Código | Case | HTTP | Cuándo |
|---:|---|---:|---|
| 1 | `baseTokenMissing` | 401 | Falta el base token en la petición |
| 2 | `baseTokenExpired` | 401 | Base token expirado |
| 3 | `baseTokenInvalid` | 401 | Base token inválido (firma, formato o claims) |
| 4 | `scopedTokenMissing` | 401 | Falta el scoped token |
| 5 | `scopedTokenExpired` | 401 | Scoped token expirado |
| 6 | `scopedTokenInvalid` | 401 | Scoped token inválido (firma, formato o claims) |
| 7 | `internalServiceTokenMissing` | 401 | Falta el token de servicio interno |
| 8 | `internalServiceTokenExpired` | 401 | Token de servicio interno expirado |
| 9 | `internalServiceTokenInvalid` | 401 | Token de servicio interno inválido (firma, issuer o audience) |
| 10 | `refreshTokenInvalid` | 401 | Refresh token inexistente o sin empleado-sucursal activo |
| 11 | `refreshTokenExpired` | 401 | Refresh token expirado |
| 12 | `refreshTokenRevoked` | 401 | Refresh token revocado |
| 13 | `authorizationCodeNotFound` | 401 | Authorization code no encontrado |
| 14 | `authorizationCodeExpired` | 401 | Authorization code expirado |
| 15 | `authorizationCodeAlreadyExchanged` | 401 | Authorization code ya canjeado por exchange code |
| 16 | `exchangeCodeNotFound` | 401 | Exchange code no encontrado |
| 17 | `exchangeCodeExpired` | 401 | Exchange code expirado |
| 18 | `exchangeCodeNotExchanged` | 401 | Exchange code usado antes de canjear el authorization code |
| 19 | `exchangeCodeAlreadyUsed` | 401 | Exchange code ya usado para registro |
| 20 | `unsupportedAuthProvider` | 400 | Provider de autenticación no soportado |
| 21 | `invalidGoogleToken` | 401 | Google ID token inválido o malformado |
| 22 | `userIdentityNotFound` | 401 | Identidad de usuario no encontrada tras el login |
| 23 | `invalidServiceCredentials` | 401 | Credenciales de servicio interno incorrectas |
| 24 | `permissionDenied` | 403 | Permiso funcional denegado |
| 25 | `scopedTokenCompanyMismatch` | 403 | Scoped token no pertenece a la compañía solicitada |
| 999 | `unknown` | — | Reservado; el backend nunca lo emite |

#### `ServerBusinessErrorCode` (tipo `BE`)

| Código | Case | HTTP | Cuándo |
|---:|---|---:|---|
| 1 | `invalidRequest` | 400 | Body/query/parámetros inválidos o faltantes |
| 2 | `invalidAmount` | 400 | Monto inválido (p. ej. menor o igual a 0) |
| 3 | `employeeNotFound` | 404 | Empleado no encontrado |
| 4 | `employeeNameRequired` | 400 | Nombre/apellido del empleado obligatorio |
| 5 | `employeeIdentityAlreadyLinked` | 409 | Identidad ya asociada a un empleado |
| 6 | `employeeNameAlreadyExists` | 409 | Nombre y apellido del empleado ya existe |
| 7 | `employeeSubsidiaryNotFound` | 404 | Relación empleado-sucursal no encontrada |
| 8 | `employeeAlreadyInSubsidiary` | 409 | El empleado ya pertenece a la sucursal |
| 9 | `employeeEmailMissing` | 400 | El empleado no tiene email |
| 10 | `employeeLimitReached` | 403 | Límite de empleados del plan alcanzado |
| 11 | `roleNotFound` | 404 | Rol no encontrado |
| 12 | `roleNameRequired` | 400 | Nombre del rol obligatorio |
| 13 | `roleOwnerReserved` | 400 | Nombre/rol `owner` reservado o no asignable |
| 14 | `systemRoleNotEditable` | 403 | Rol de sistema no editable |
| 15 | `companyNotFound` | 404 | Compañía no encontrada |
| 16 | `companyNameAlreadyExists` | 409 | Nombre de compañía ya existe |
| 17 | `companyNameRequired` | 400 | Nombre de compañía obligatorio |
| 18 | `companyRucRequired` | 400 | RUC de compañía obligatorio |
| 19 | `subsidiaryNotFound` | 404 | Sucursal no encontrada |
| 20 | `subsidiaryNameAlreadyExists` | 409 | Nombre de sucursal ya existe |
| 21 | `subsidiaryNameRequired` | 400 | Nombre de sucursal obligatorio |
| 22 | `subsidiaryUnchanged` | 400 | Actualización de sucursal sin cambios |
| 23 | `subsidiaryLimitReached` | 403 | Límite de sucursales del plan alcanzado |
| 24 | `invitationNotFound` | 404 | Invitación no encontrada |
| 25 | `invitationNotPending` | 409 | Invitación no está pendiente |
| 26 | `invitationExpired` | 410 | Invitación expirada |
| 27 | `invitationEmailMismatch` | 403 | Invitación pertenece a otro email |
| 28 | `invitationAlreadyPending` | 409 | Ya existe invitación pendiente para esa sucursal |
| 29 | `invitationAlreadyAccepted` | 409 | Invitación ya aceptada para esa sucursal |
| 30 | `productNotFound` | 404 | Producto no encontrado |
| 31 | `productNameRequired` | 400 | Nombre de producto obligatorio |
| 32 | `productNameAlreadyExists` | 409 | Nombre de producto ya existe |
| 33 | `productBarcodeAlreadyExists` | 409 | Código de barras ya existe |
| 34 | `productSubsidiaryNotFound` | 404 | Relación producto-sucursal no encontrada |
| 35 | `productLimitReached` | 403 | Límite de productos del plan alcanzado |
| 36 | `customerNotFound` | 404 | Cliente no encontrado |
| 37 | `customerNameAlreadyExists` | 409 | Nombre y apellido del cliente ya existe |
| 38 | `customerLimitReached` | 403 | Límite de clientes del plan alcanzado |
| 39 | `saleCartEmpty` | 400 | Venta sin productos |
| 40 | `saleTotalMismatch` | 400 | Total enviado no coincide con el cálculo de la BD |
| 41 | `outOfStock` | 409 | Stock insuficiente |
| 42 | `saleAlreadyExists` | 409 | Ya existe una venta con el mismo ID |
| 43 | `saleDetailAlreadyExists` | 409 | Ya existe un detalle de venta con el mismo ID |
| 44 | `planNotFound` | 404 | Plan no encontrado |
| 45 | `planNameAlreadyExists` | 409 | Nombre de plan ya existe |
| 46 | `planFeatureInvalid` | 400 | Feature de plan inválida |
| 47 | `planNotAvailable` | 409 | Plan no disponible |
| 48 | `planNotFounder` | 409 | El plan no es de tipo fundador |
| 49 | `planUpgradeNotAllowed` | 400 | Upgrade de plan no permitido por esa vía |
| 50 | `planDowngradeNotAllowed` | 400 | Downgrade a plan fundador no permitido |
| 51 | `founderPlanAlreadyUsed` | 409 | Usuario ya tiene plan fundador en otra compañía |
| 52 | `subscriptionNotFound` | 404 | Suscripción no encontrada |
| 53 | `subscriptionRenewalNotAllowed` | 409 | Renovación fuera de la ventana permitida |
| 54 | `paymentNotFound` | 404 | Pago no encontrado |
| 55 | `paymentOrderAlreadyExists` | 409 | Ya existe orden de pago para ese pago |
| 56 | `paymentOrderMalformed` | 409 | Orden de pago malformada |
| 57 | `paymentDataMismatch` | 409 | Datos de pago no coinciden (cic, moneda, monto, etc.) |
| 58 | `paymentNotPending` | 409 | Pago u orden no está pendiente |
| 59 | `paymentAlreadyPaid` | 409 | Pago ya pagado |
| 60 | `appConfigNotFound` | 404 | Configuración de app no encontrada |
| 61 | `unsupportedPlatform` | 400 | Plataforma no soportada |
| 999 | `unknown` | — | Reservado; el backend nunca lo emite |

### Contrato de decodificación

```swift
public enum ServerError: Sendable, Equatable {
    case auth(ServerAuthErrorCode)
    case business(ServerBusinessErrorCode)
    case unknown(APIErrorResponse)
}

public extension APIErrorResponse {
    func asServerError() -> ServerError {
        switch type {
        case ErrorCategory.auth.rawValue:
            if let code = ServerAuthErrorCode(rawValue: code), code != .unknown {
                return .auth(code)
            }
        case ErrorCategory.business.rawValue:
            if let code = ServerBusinessErrorCode(rawValue: code), code != .unknown {
                return .business(code)
            }
        default:
            break
        }
        return .unknown(self) // conserva type, code, message y requestId reales
    }
}
```

- Tipo conocido + código conocido → `.auth` / `.business`.
- Tipo desconocido, código desconocido o `999` → `.unknown(APIErrorResponse)` sin perder los primitivos.
- `florshop-dtos` no contiene textos de UI, acciones ni descripciones locales: eso vive en cada cliente.

## Etapa 2 — Librerías

### 2.1 `florshop-auth-client`

No crea dependencia nueva ni un enum de errores propio: ya depende de `florshop-dtos` (por `AuthorizationResponse`) y ahora importa `FlorShopDTOs` también para lanzar directamente `ServerAuthErrorCode` de `florshop-dtos`, que conforma `Error` en la Etapa 1.

Usar directamente `ServerAuthErrorCode` (solo los casos de token 1–9):

- Header ausente (`X-User-BaseToken`, `X-User-ScopedToken`, bearer del servicio interno) → lanzar `.baseTokenMissing` (1), `.scopedTokenMissing` (4), `.internalServiceTokenMissing` (7).
- En `verifyBaseToken(_:)`, `verifyScopedToken(_:)` y `verify(_:)` (incluye `verifyClaims`), capturar `JWTError`:
  - `errorType == .claimVerificationFailure && failedClaim is ExpirationClaim` → `.baseTokenExpired` (2) / `.scopedTokenExpired` (5) / `.internalServiceTokenExpired` (8).
  - Cualquier otro `JWTError` (firma, formato, key, claims) → `.baseTokenInvalid` (3) / `.scopedTokenInvalid` (6) / `.internalServiceTokenInvalid` (9).
- En `InternalServiceTokenPayload.verifyClaims`, el `iss`/`aud` incorrecto → `.internalServiceTokenInvalid` (9) (hoy lanza `Abort(.unauthorized)`).
- Si la librería necesita distinguir un error de token adicional, se agrega primero el nuevo caso al final de `ServerAuthErrorCode` en `florshop-dtos` (nunca renumerar ni reutilizar) y se actualiza la tabla de status; la librería solo lanza códigos de token que le corresponden.
- `ServerAuthErrorCode` no conforma `AbortError` ni se necesita compatibilidad con `ErrorMiddleware.default`: todos los backends usarán su middleware nuevo, capturarán `ServerAuthErrorCode` y responderán el sobre con el status centralizado (401 para los códigos 1–9).
- La identidad del error es el caso del enum, nunca el texto de un `reason`.
- Errores al obtener las llaves/JWKS (red, endpoint caído) **no** se convierten en token inválido: se dejan propagar tal cual (en `FlorShopCore` terminan en 500 genérico).
- Cualquier otro error no `JWTError` se propaga sin envolver.
- No queda ningún `Abort` en la librería para errores de token; `JWT+FlorShop.swift` importa `FlorShopDTOs`.

En `Sources/Payloads/ScopedTokenPayload.swift`:

- `AuthorizationContextMiddleware` lanza `ServerAuthErrorCode.scopedTokenMissing` (4) en lugar de `Abort(.unauthorized, reason: "No se encontró el scoped token validado")`.

### 2.2 `florshop-networking`

Alcance acotado a transporte y HTTP. **No depende de `florshop-dtos`** y no decodifica `APIErrorResponse`: eso lo hace cada cliente con su propio mapper.

`Sources/NetworkErrors.swift`:

- Nuevo error HTTP público que conserve la respuesta cruda:
  ```swift
  public struct HTTPError: Error, Sendable {
      public let statusCode: Int
      public let rawBody: Data
      // Opcional: headers [String: String]
  }
  ```
  Sin `APIErrorResponse?` ni lógica de dominio.
- Dejar públicos los errores de transporte/decodificación reales: `badURL`, `invalidResponse`, `encodingFailed`, `decodingFailed` (pueden vivir en `NetworkError` hecho `public`, o en un tipo de transporte público equivalente).
- Eliminar los casos que duplicaban respuestas del servidor: `notFound`, `internalServerError`, `unknownError(statusCode:)`, `serverError(String)`.
- Eliminar también los casos no usados `requestFailed` y `dataNotFound`.
- `URLError` de `URLSession` se propaga tal cual (no se envuelve en `requestFailed`).

`Sources/NetworkManager.swift`:

- `processResponse` devuelve `Void` solo para `200...299`; para cualquier otro status lanza `HTTPError(statusCode: httpResponse.statusCode, rawBody: data ?? Data())`.
- `perform<T>`, `perform(_:)` y `downloadFile` usan el mismo `processResponse`.
- `decodeData` sigue lanzando `decodingFailed` si un 2xx no decodifica al tipo esperado.
- `NetworkManager` no castea a `ServerError`, no conoce `AE`/`BE` y no decide mensajes.

`Sources/NetworkRequestProtocol.swift`:

- Quitar el `print(jsonData.jsonString())` sin condición. Los bodies de request/response solo se registran a través de `NetworkLogger` respetando `isDebug` y sin volcar bodies sensibles (tokens, contraseñas, datos de pago).

Uso:

- Cada cliente que consuma la API (`FlorShopWeb`, iOS y los servicios Vapor que llamen a otros) decodifica `APIErrorResponse` desde `HTTPError.rawBody` usando `florshop-dtos`; si la decodificación falla, el error HTTP queda como desconocido/genérico.
- `FlorShopCore` usa `NetworkManager` para Culqi: ahí `HTTPError`, `URLError` o timeout de la pasarela se tratan como fallo del proveedor → 500 genérico, sin intentar interpretar un envelope de error.

## Etapa 3 — `FlorShopCore`

### 3.1 Tipo de error de dominio y status centralizado

Crear `Sources/App/Errors/APIError.swift`:

```swift
enum APIError: Error, Sendable, Equatable {
    case auth(ServerAuthErrorCode, message: String)
    case business(ServerBusinessErrorCode, message: String)

    func response(requestId: String) -> APIErrorResponse {
        switch self {
        case let .auth(code, message):
            .init(type: ErrorCategory.auth.rawValue, code: code.rawValue, message: message, requestId: requestId)
        case let .business(code, message):
            .init(type: ErrorCategory.business.rawValue, code: code.rawValue, message: message, requestId: requestId)
        }
    }
}
```

- `APIError` lleva solo tipo/código/mensaje técnico. No lleva `status` ni `requestId`.
- El status se centraliza en una extensión `APIError.status` con un único `switch` por código, implementando la columna HTTP de las tablas de la Etapa 1 (auth: 401 salvo `unsupportedAuthProvider` 400 y `permissionDenied`/`scopedTokenCompanyMismatch` 403; business: 400/403/404/409/410 según la tabla). Ningún controller/service elige status.
- No se permite `.unknown`: si por error se llegara a construir `APIError` con `.unknown`, el middleware lo trata como 500 interno y lo registra en logs; nunca se emite `999`.
- Helper `InternalServerError: Error` (mensaje técnico) para condiciones de configuración/inconsistencia que deben responder 500 genérico.

### 3.2 Middleware de errores y `requestId`

La configuración de middlewares va en un archivo aparte en `Sources/App/Configuration` siguiendo el patrón de los demás (`Application+...swift`), p. ej. `Application+ErrorHandling.swift` con `func configureErrorHandling()`, llamado desde `configure.swift`. No se deja inline en `configure.swift`.

```swift
extension Application {
    func configureErrorHandling() {
        self.middleware = .init() // quita RouteLoggingMiddleware + ErrorMiddleware.default por defecto
        self.middleware.use(RequestIDResponseMiddleware())          // outermost: agrega X-Request-Id a toda respuesta
        self.middleware.use(RouteLoggingMiddleware(logLevel: .info)) // opcional, equivalente al default
        self.middleware.use(ErrorMiddleware { req, error in
            APIErrorHandler.makeResponse(error, on: req)
        })
    }
}
```

- `RequestIDResponseMiddleware` toma `req.id`, llama a `next.respond(to:)` y agrega `X-Request-Id: req.id` a la respuesta (éxito o error).
- `ErrorMiddleware` (closure personalizado) o un `APIErrorMiddleware` propio se registra último para capturar todo lo que venga de rutas y middlewares internos. La respuesta lleva `Content-Type: application/json` y `X-Request-Id`.
- No se crea otro mecanismo de request id: Vapor `Request` ya lee `X-Request-Id` o genera un UUID y lo pone en `req.id` y en el metadata del logger.

Orden de resolución en `APIErrorHandler.makeResponse(_:on:)`:

1. `APIError` → `error.response(requestId: req.id)`, status `error.status`; log con código y `req.id`.
2. `ServerAuthErrorCode` lanzado por `florshop-auth-client` (o por guards manuales de token) → envelope de auth con `requestId: req.id` y status según la tabla centralizada (401 para los códigos de token 1–9), usando un mensaje técnico derivado del caso. Si el código fuera `.unknown`, tratarlo como 500 fallback y registrarlo en logs.
3. `DecodingError` o error de `req.content.decode` (`Abort` 400/415 de Vapor) → `BE.invalidRequest` (1), status 400, envelope.
4. `RouteNotFound` / 404 / 405 de routing → conservar el status original con cuerpo fallback `{"message", "requestId"}` sin `type`/`code` (no es un error de dominio).
5. Cualquier otro error (`InternalServerError`, `JWTError` no esperado, `HTTPError`/`URLError` de Culqi, errores de Fluent/Postgres, `Abort` de configuración) → 500 con cuerpo fallback **sin `type`/`code`**:
   ```json
   { "message": "Internal server error", "requestId": "<req.id>" }
   ```
   El detalle completo se registra en logs del servidor con `req.id`; no se filtra al cliente.

Reglas del sobre:

- Error tipado: `{"type":"AE"|"BE","code":N,"message":"...","requestId":"<req.id>"}` + status de la tabla + header `X-Request-Id`.
- Fallback 500 y routing 404/405: `{"message":"...","requestId":"<req.id>"}` + status + header `X-Request-Id`, sin `type`/`code`.
- El cliente que recibe el fallback sin envelope lo trata como error genérico de cliente.

### 3.3 Reescritura total de los errores actuales

No se deja ningún `throw Abort(...)` alcanzable por HTTP. Se reescriben todos en esta etapa:

- Conservar `Sources/Modules/Auth/Models/Payloads/JWT+Auth.swift` (`req.jwt.selfflorshop`). No es un duplicado: es una extensión para agilizar la validación dentro de `FlorShopCore`, que es quien emite y publica la llave pública, por lo que verifica contra la llave en memoria (`application.jwt.keys`) sin pegarle a su propio endpoint de JWKS. Reescribirlo para lanzar `ServerAuthErrorCode` (casos 1–9) igual que `florshop-auth-client`: header ausente → `*Missing`, `JWTError` expirado → `*Expired`, otro `JWTError` → `*Invalid`; el token interno además valida `exp`, `iss` y `aud` (`FLORSHOP_JWT_ISSUER` faltante → `InternalServerError`). Las llamadas siguen usando `req.jwt.selfflorshop`.
- Eliminar `SaleError` y `SaleDetailError` de `SaleController.swift`.
- Reemplazar cada `throw Abort(...)` de controllers, services y models por `APIError.auth`/`.business` o por `ServerAuthErrorCode` (para guards manuales de token), usando los códigos del catálogo. Los `Abort` de arranque (`EnvironmentVariables`, `entrypoint.swift`) no son HTTP y se quedan igual.
- `RefreshToken.validate()`: expirado → `APIError.auth(.refreshTokenExpired, ...)`; revocado → `APIError.auth(.refreshTokenRevoked, ...)`. El "inválido" viene del lookup nil en `AuthController.refreshScopedToken` → `.refreshTokenInvalid`. Todos responden 401.
- `AuthorizationCode`: `exchange`/`useForRegistration` lanzan `AE` 13–19 según el caso.
- `AuthController`: decode/params inválidos → `BE.invalidRequest` (1); `UserIdentity not found` en login → `AE.userIdentityNotFound` (22); credenciales de servicio incorrectas → `AE.invalidServiceCredentials` (23); configuración faltante (env vars, key path, redirect URL) → `InternalServerError`.
- `GoogleAuthProvider`: envolver `JWTError` (verify + mapper) → `AE.invalidGoogleToken` (21), también claims malformados. `AuthProviderManager`: provider no soportado → `AE.unsupportedAuthProvider` (20).
- Checks de permisos (`req.authorizationContext?.has(...) == false` o equivalentes) → `AE.permissionDenied` (24), 403. Scoped token de otra compañía en billing → `AE.scopedTokenCompanyMismatch` (25), 403.
- Límites de plan: si el límite no está configurado / el ID del plan es nil → `InternalServerError` (500); si el límite configurado ya se alcanzó → `employeeLimitReached` (10), `subsidiaryLimitReached` (23), `productLimitReached` (35) o `customerLimitReached` (38), 403.
- IDs nil, fechas de expiración no calculables, faltantes de env vars/claves de Culqi, fallos de red/Culqi, datos internos inconsistentes ("Owner role id not found", "Permission id not found", "User subsidiary relation not found", "Failed to generate Id...", etc.) → `InternalServerError` (500 genérico).
- Errores de persistencia de Fluent/Postgres no se envuelven: caen al fallback 500 genérico del middleware.

Guía de mapeo de los errores actuales (los textos son solo para ubicar el throw; la identidad pasa a ser el código):

| Módulo / origen actual | Nuevo código |
|---|---|
| `"Missing user token"`, `"Missing Base Token"`, `"Missing Scoped Token"`, `"No se encontró el scoped token validado"` | `ServerAuthErrorCode` (AE 1–9) / `req.jwt.florshop` |
| `"El usuario no tiene permiso para ..."`, `"No tienes permiso para administrar la facturación..."`, `"El usuario no pertenece a esta subsidiaria"` | `AE.permissionDenied` (24) |
| `"El scoped token no pertenece a la compañía"` | `AE.scopedTokenCompanyMismatch` (25) |
| `"Must specify ..."`, `"Invalid request"`, `"Missing invitationCic"`, `"Invalid request, need a refresh token"` | `BE.invalidRequest` (1) |
| `"El monto debe ser mayor a 0"` | `BE.invalidAmount` (2) |
| `"Employee not found"`, `"El empleado no existe para esta sucursal"`, `"User not exist"`, `"User not found"`, `"El producto no existe para ser actualizado"` (bug en `EmployeeController`, es empleado) | `BE.employeeNotFound` (3) |
| `"El nombre y apellido son obligatorios"` | `BE.employeeNameRequired` (4) |
| `"Esta identidad ya está asociada a un empleado"` | `BE.employeeIdentityAlreadyLinked` (5) |
| `"El nombre y apellido del empleado ya existe"` | `BE.employeeNameAlreadyExists` (6) |
| `"EmployeeSubsidiary no existe"`, `"user not found in this subsidiary"` | `BE.employeeSubsidiaryNotFound` (7) |
| `"El empleado ya pertenece a esta subsidiaria"` | `BE.employeeAlreadyInSubsidiary` (8) |
| `"Employee don't have an email"` | `BE.employeeEmailMissing` (9) |
| `"Se alcanzó el límite de empleados del plan"` | `BE.employeeLimitReached` (10) |
| `"El rol no existe"`, `"El rol no existe en esta subsidiaria"`, `"role not found for subsidiary"`, `"Role does not exist in this subsidiary"` | `BE.roleNotFound` (11) |
| `"El nombre del rol no puede estar vacío"` | `BE.roleNameRequired` (12) |
| `"No se puede utilizar el nombre owner"`, `"No se puede crear otro rol owner"`, `"Owner role can't be assigned"` | `BE.roleOwnerReserved` (13) |
| `"Los roles del sistema no se pueden editar"` | `BE.systemRoleNotEditable` (14) |
| `"Company not found"`, `"Company not founf"`, `"La compañia no existe"`, `"La compañía no existe"`, `"Company not exist"` | `BE.companyNotFound` (15) |
| `"A company with the name ... already exists"`, `"Company name already exist"`, `"This name is already in use"` | `BE.companyNameAlreadyExists` (16) |
| `"El nombre de la compañia no puede estar vacio"` | `BE.companyNameRequired` (17) |
| `"El RUC de la compania no puede estar vacio"` | `BE.companyRucRequired` (18) |
| `"subsidiary not found"`, `"Subsidiary no encontrado para actualizar"`, `"La subsidiaria no existe"`, `"La subsidiaria no existe"` (product/employee) | `BE.subsidiaryNotFound` (19) |
| `"La subsidiaria con este nombre ya existe"`, `"Subsidiary name already exist"` | `BE.subsidiaryNameAlreadyExists` (20) |
| `"El nombre de la subsidiaria no puede estar vacio"` | `BE.subsidiaryNameRequired` (21) |
| `"Not Updated, is equal"` | `BE.subsidiaryUnchanged` (22) |
| `"Se alcanzó el límite de subsidiarias activas del plan"` | `BE.subsidiaryLimitReached` (23) |
| `"Invitation not found"`, `"Invitation not found for this subsidiary"` (API) | `BE.invitationNotFound` (24) |
| `"Invitation is not pending"` | `BE.invitationNotPending` (25) |
| `"Invitation expired"` | `BE.invitationExpired` (26) |
| `"This invitation belongs to another email"` | `BE.invitationEmailMismatch` (27) |
| `"El empleado ya tiene una invitación pendiente para esta subsidiaria"` | `BE.invitationAlreadyPending` (28) |
| `"La invitación ya fue aceptada para esta subsidiaria"` | `BE.invitationAlreadyAccepted` (29) |
| `"El producto no existe para ser actualizado"`, `"Product not exist"` | `BE.productNotFound` (30) |
| `"El nombre del producto no puede ser vacio"` | `BE.productNameRequired` (31) |
| `"El nombre del producto ya existe"` | `BE.productNameAlreadyExists` (32) |
| `"El codigo de barras del producto ya existe"` | `BE.productBarcodeAlreadyExists` (33) |
| `"ProductSubsidiary no existe"`, `"No se encontro este producto en la subsidiaria"` | `BE.productSubsidiaryNotFound` (34) |
| `"Se alcanzó el límite de productos activos del plan"` | `BE.productLimitReached` (35) |
| `"El cliente no existe"`, `"El cliente no existe para ser actualizado"` | `BE.customerNotFound` (36) |
| `"El nombre y apellido del cliente ya existe"` | `BE.customerNameAlreadyExists` (37) |
| `"Se alcanzó el límite de clientes activos del plan"` | `BE.customerLimitReached` (38) |
| `"No se encontro productos en la solicitud de venta"` | `BE.saleCartEmpty` (39) |
| `"Monto no coincide con el calculo de la BD..."` | `BE.saleTotalMismatch` (40) |
| `"No hay stock suficiente"` | `BE.outOfStock` (41) |
| `SaleError.alreadyExist` | `BE.saleAlreadyExists` (42) |
| `SaleDetailError.alreadyExist` | `BE.saleDetailAlreadyExists` (43) |
| `"Plan don't exist"`, `"plan not found"`, `"Plan not found"`, `"Plan not exist"` | `BE.planNotFound` (44) |
| `"Plan name already exists"` | `BE.planNameAlreadyExists` (45) |
| `"Feature must have exactly one value"` | `BE.planFeatureInvalid` (46) |
| `"Plan is not available"` | `BE.planNotAvailable` (47) |
| `"Plan is not a founder"` | `BE.planNotFounder` (48) |
| `"No puedes actualizar a un plan más alto por este medio"` | `BE.planUpgradeNotAllowed` (49) |
| `"No se permite bajar a un plan fundador luego de un plan de pago"` | `BE.planDowngradeNotAllowed` (50) |
| `"User already has a founder suscription in another company"` | `BE.founderPlanAlreadyUsed` (51) |
| `"subscriptionCic not found"`, `"suscription not found"` | `BE.subscriptionNotFound` (52) |
| `"Para renovar son necesarios 5 dias de antelación antes de la fecha de vencimiento"` | `BE.subscriptionRenewalNotAllowed` (53) |
| `"Culqi order already exist for payment with cic: ..."` | `BE.paymentOrderAlreadyExists` (55) |
| `"Culqi order malformed"`, `"prorated is not boolean"` | `BE.paymentOrderMalformed` (56) |
| `"paymentCic not match"`, `"paymentCic is not equal"`, `"userCic not match"`, `"companyCic not match"`, `"planCic not match"`, `"currencyCode not match"`, `"payment amount is not equal"`, `"User cic not match"` | `BE.paymentDataMismatch` (57) |
| `"currency order response is not pending"`, `"payment general status is not pending"`, `"payment order status is not pending"` | `BE.paymentNotPending` (58) |
| `"chargeStatus is paid"` | `BE.paymentAlreadyPaid` (59) |
| `AppConfig` lookup nil (`getByPlatform`, `update`) | `BE.appConfigNotFound` (60) |
| `"platform"` ausente o inválido en `appconfig` | `BE.unsupportedPlatform` (61) |
| `"No se encontró el límite de ... del plan"` (límite no configurado) | `InternalServerError` (500) |
| `"Employee id no encontrado"`, `"Product id no encontrado"`, `"Plan id not generated"`, `"Suscription no tiene un ID"`, `"No se pudo calcular la fecha de expiración..."`, `"Culqi private key not set"`, `"Culqi order not found"`, `"JWT_ISSUER not configured"`, `"Missing env vars"`, `"Failed to generate Id..."` | `InternalServerError` (500) |

Notas de cierre de la etapa:

- `SaleController` y demás controllers ya no usan `Abort` ni errores propios con `AbortError`.
- `BillingAuthProvider` ("Company not found") → `BE.companyNotFound` (15).
- Revisión manual mínima al terminar (sin escribir tests): envelope tipado, 500 fallback con `requestId`, y error de token (`ServerAuthErrorCode`) en un middleware/ruta.

## Etapa 4 — Resto de backends Vapor (no aplica)

- `FlorShopBilling`, `FlorShopAuth` y `FlorShopPlatform` dejaron de existir como servicios independientes: todas sus funciones viven en `FlorShopCore` (monolito modular) y quedaron cubiertas por la Etapa 3. No hay que migrarlos por separado.
- `FlorShopImages` no depende de `florshop-dtos` y es un servicio independiente/genérico fuera del ecosistema FlorShop: no se modifica ni forma parte de este plan.
- Cualquier servicio Vapor futuro que se integre al ecosistema debe adoptar el mismo modelo: `APIErrorResponse` de `florshop-dtos`, middleware propio que reemplaza `ErrorMiddleware.default`, status centralizado por código, header `X-Request-Id` con `req.id` y fallback 500 `{"message","requestId"}` sin `type`/`code`.

## Etapa 5 — `FlorShopWeb`

Implementada con una capa de error propia en `Sources/Errors/` (`WebError`, `WebClientErrorCode`, `WebErrorMapper`, `WebErrorCatalog`, `WebErrorHandler`, `WebSessionManager`) y middlewares propios (`RequestIDResponseMiddleware`, `WebErrorMiddleware`).

- Importa `florshop-dtos` y `florshop-networking`. `WebErrorMapper` traduce cualquier error capturado a `WebError` (origen, categoría, código, descriptor local, mensaje local, `requestId` y status):
  - `HTTPError` → decodificar `APIErrorResponse` desde `rawBody` → `asServerError()` → descriptor local de `ServerAuthErrorCode`/`ServerBusinessErrorCode` con su mensaje local; el `message` técnico y el `requestId` del backend se conservan solo para logs/soporte.
  - `HTTPError` sin envelope decodificable (fallback 500, 404/405 de routing, HTML de proxy) → error genérico de cliente `C-SE-999` con el status original; nunca se muestra el body crudo.
  - `ServerError.unknown(APIErrorResponse)` o `999` → descriptor genérico de cliente `C-SE-999`, guardando `type`, `code`, `message` y `requestId` crudos en logs.
  - `URLError` (timeout → `C-NE-002`, resto → `C-NE-001`) y `NetworkError` (`badURL` `C-NE-003`, `invalidResponse` `C-NE-004`, `decodingFailed` `C-SE-001`, `encodingFailed` `C-SE-002`) → errores de cliente `C-NE`/`C-SE`.
  - `DecodingError` y `Abort` 400/415 de Vapor → `C-BE-001`; routing 404/405 → `C-SE-999` con el status original.
  - Errores propios del web → origen `C`: cookie/sesión ausente `C-AE-001`, autorización de compañía `C-AE-002`, permiso local de facturación `C-AE-003`, validación local `C-BE-001`, error interno `C-SE-003`.

Códigos de cliente definidos para el web (numeración propia, no congelada como contrato servidor):

| Código | Caso | Uso |
|---|---|---|
| `C-AE-001` | `sessionMissing` | Cookie/sesión ausente o inválida |
| `C-AE-002` | `authorizationMismatch` | Scoped token de otra compañía |
| `C-AE-003` | `permissionDenied` | Permiso local de facturación denegado |
| `C-BE-001` | `invalidRequest` | Validación local, decode o `Abort` 400/415 |
| `C-NE-001` | `connectionFailed` | `URLError` de conexión |
| `C-NE-002` | `timeout` | `URLError.timedOut` |
| `C-NE-003` | `badURL` | `NetworkError.badURL` |
| `C-NE-004` | `invalidResponse` | `NetworkError.invalidResponse` |
| `C-SE-001` | `decodingFailed` | `NetworkError.decodingFailed` |
| `C-SE-002` | `encodingFailed` | `NetworkError.encodingFailed` |
| `C-SE-003` | `internalError` | Error inesperado/local del web |
| `C-SE-999` | `unknown` | Envelope desconocido/`999`, fallback HTTP o routing |

- Reemplazados todos los catch genéricos `ErrorContextHandler.handle` de los controllers (`PaymentController`, `CompanyController`, `CompleteExtraInfoController`, `PlansController`, `AuthCompleteController`, `RegisterCompanyController`, `RegisterComplaintsController`, `TestController`, `LandingController`, etc.) por `WebErrorHandler.handle(error, on: req)`; `ErrorContextHandler` se eliminó.
- Las plantillas Leaf (`Resources/Views/error/`) muestran el descriptor local, un mensaje local y el `requestId` de soporte; nunca el `reason` ni el `message` técnico del backend. La vista es una tarjeta centrada con estilo propio.
- Logs: `message` técnico + `requestId` del web + `requestId` de soporte/backend + primitivos crudos (`rawType`, `rawCode`, `rawMessage`, `rawRequestId`).
- Acciones por código:
  - Scoped token expirado (`S-AE-005`) → intentar refresh con `POST /auth/refresh` usando el refresh token de la sesión; si funciona se actualiza la sesión y se redirige a la URL actual (GET). Si no hay refresh token o el refresh falla con error de sesión (`S-AE-010`/`011`/`012`), se limpia sesión/cookie y se redirige a login. Si el refresh falla por red, se muestra el error `C-NE` sin cerrar sesión.
  - Base token inválido/expirado/ausente (`S-AE-001`/`002`/`003`) y refresh inválido/expirado/revocado (`S-AE-010`/`011`/`012`) → limpiar sesión/cookie y redirigir a login.
  - Resto de errores (incluidos `C-NE`) → página de error con descriptor local y referencia; **no se ofrecen reintentos** (ni automáticos ni botones) en ningún flujo.
- El propio `FlorShopWeb` (como servidor Vapor/Leaf) tampoco deja `ErrorMiddleware.default`: `Application+ErrorHandling.swift` registra `RequestIDResponseMiddleware`, `RouteLoggingMiddleware` y `WebErrorMiddleware`. Las respuestas HTML usan la página de error con status adecuado; las respuestas JSON usan `APIErrorResponse` para errores tipados del servidor y fallback `{"message","requestId"}` para errores de cliente/desconocidos. `X-Request-Id` se agrega a toda respuesta.

## Etapa 6 — iOS

Implementación total en la app iOS (cliente/frontend, origen `C` para errores propios y origen `S` para lo que devuelve el backend). No se modifica `florshop-networking` ni `florshop-dtos` en esta etapa: iOS ya importa `FlorShopDTOs` y `NetworkManager` ya entrega `HTTPError(statusCode:rawBody:)`, `NetworkError` o el `URLError` original. Los pins y versiones se actualizan recién en la Etapa 7.

### 6.1 Punto de partida y alcance

- El sobre y los códigos del servidor viven en `florshop-dtos`: `ErrorOrigin`, `ErrorCategory`, `APIErrorResponse`, `ServerError`, `ServerAuthErrorCode` (`AE` 1–25 + `unknown = 999`) y `ServerBusinessErrorCode` (`BE` 1–61 + `unknown = 999`).
- iOS elimina su `ErrorCategory` local duplicada y usa `ErrorOrigin` y `ErrorCategory` de `FlorShopDTOs`. Todos los archivos que los referencian importan `FlorShopDTOs`.
- Los enums `AppErrorCode`/`AuthErrorCode`/`BusinessErrorCode`/`NetworkErrorCode`/`SystemErrorCode` actuales son prototipos no cerrados y se reemplazan por el catálogo final de cliente de la sección 6.4. Su numeración comienza en 1 por categoría y no pretende ser contrato del servidor.
- La identidad de un error en iOS es `origin` + `category` + `code`; el texto del `message` técnico del backend nunca se usa como identidad ni se muestra al usuario.
- Cancelaciones (`CancellationError`, `URLError.cancelled`) se ignoran: `ErrorMapper.map` devuelve `nil`, no se loguean como error de usuario ni muestran alerta.
- No se escriben tests (decisión transversal). La validación al cerrar la etapa es manual con los escenarios de la sección 6.9.

### 6.2 Modelo final de iOS

`AppError` pasa a llevar origen, acción y datos técnicos para logs:

```swift
import FlorShopDTOs

nonisolated enum AppErrorAction: Sendable, Equatable {
    case none
    case logout
}

nonisolated struct AppError: Error, Sendable, LocalizedError {
    let origin: ErrorOrigin
    let category: ErrorCategory
    let code: Int
    let descriptor: ErrorDescriptor
    let action: AppErrorAction
    /// Mensaje técnico del backend o detalle local. Solo para logs; nunca se muestra.
    let technicalMessage: String?
    /// `requestId` del backend (envelope o fallback `{message, requestId}`). Solo para logs/soporte.
    let requestId: String?
    /// Status HTTP original si el error vino de `HTTPError`.
    let statusCode: Int?
    /// Código original de transporte/SO (`URLError.code`, `OSStatus`, etc.).
    let underlyingCode: Int?
    /// Envelope crudo si el servidor devolvió `APIErrorResponse` (incluido `unknown`/`999`).
    let rawServerError: APIErrorResponse?
    let isGenericFallback: Bool

    /// Código visible: "S-AE-005", "C-NE-001", etc.
    var fullCode: String {
        "\(origin.rawValue)-\(category.rawValue)-\(String(format: "%03d", code))"
    }

    var userMessage: String {
        descriptor.showsCode
            ? "[\(fullCode)] \(descriptor.userMessage)"
            : descriptor.userMessage
    }

    var errorDescription: String? { userMessage }
}
```

`ErrorDescriptor` incorpora título y mantiene el modo de visualización:

```swift
nonisolated struct ErrorDescriptor: Sendable, Equatable {
    let title: String
    let userMessage: String
    let display: ErrorDisplayMode   // .alert | .silent
    let showsCode: Bool
}
```

Constructores de `AppError` (equivalente a `WebError.client/serverAuth/serverBusiness/unknownServer`):

- `.client(_ code: AppErrorCode, userMessage: String? = nil, technicalMessage: String? = nil, requestId: String? = nil, statusCode: Int? = nil, underlyingCode: Int? = nil)` → `origin: .client`, categoría/código/descriptor/acción del `AppErrorCode`.
- `.serverAuth(_ code: ServerAuthErrorCode, statusCode: Int?, technicalMessage: String?, requestId: String?, raw: APIErrorResponse)` → `origin: .server`, categoría `.auth`, `code: code.rawValue`, descriptor local de `ServerErrorCatalog`, `action` según la tabla de acciones, `rawServerError: raw`.
- `.serverBusiness(_ code: ServerBusinessErrorCode, ...)` → `origin: .server`, categoría `.business`, `code: code.rawValue`, descriptor local, `action: .none`, `rawServerError: raw`.
- `.unknownServer(_ raw: APIErrorResponse, statusCode: Int?, fallbackRequestId: String?)` → `origin: .client`, categoría `.system`, `code: 999` (`C-SE-999`), descriptor genérico de cliente, `rawServerError: raw`, `requestId: raw.requestId ?? fallbackRequestId`, `technicalMessage` con `type/code/message/status` reales.

Reglas del descriptor local:

- `ServerAuthErrorCode` y `ServerBusinessErrorCode` tienen descriptor local en iOS (`ServerErrorCatalog.swift`), con los mismos textos que `WebErrorCatalog` de `FlorShopWeb` (títulos derivados de categoría/status con la misma tabla que web). `unknown = 999` no tiene descriptor de servidor: nunca se construye `S-AE-999`/`S-BE-999`.
- Los códigos de cliente tienen su propio descriptor local en los archivos de categoría de `Domain/Errors/` (`AuthErrorCode.swift`, `BusinessErrorCode.swift`, `NetworkErrorCode.swift`, `SystemErrorCode.swift`, con `AppErrorCode` como protocolo común).
- Al usuario se le muestra `descriptor.title` como título de alerta y `AppError.userMessage` como mensaje (incluye el código entre corchetes, p. ej. `[S-AE-005] Tu autorización para esta tienda expiró.`).
- `technicalMessage`, `requestId`, `statusCode`, `underlyingCode` y `rawServerError` se guardan solo para logs/soporte; nunca se muestran en la UI ni se incluyen en `AlertInfo`.

### 6.3 Casteo central en `ErrorMapper`

`Domain/Errors/ErrorMapper.swift` se reescribe como único punto de traducción de cualquier `Error` a `AppError?` (devuelve `nil` solo para cancelaciones). No existen ya `LocalStorageError`, `BusinessLogicError` ni `PresentationError`: todos los errores locales se lanzan como `AppError.clientAuth(...)`, `clientBusiness(...)`, `clientNetwork(...)` o `clientSystem(...)`. Orden de resolución:

1. `CancellationError`, `URLError` con `.cancelled` o `NSError` de `NSURLErrorDomain` con `-999` → `nil`.
2. `AppError` → se devuelve tal cual.
3. `HTTPError` → se intenta `JSONDecoder().decode(APIErrorResponse.self, from: rawBody)`:
   - Decodifica y `response.asServerError()` da `.auth(code)` → `AppError.serverAuth(code, statusCode: httpError.statusCode, technicalMessage: response.message, requestId: response.requestId, raw: response)`. Código visible `S-AE-<code>`, acción según tabla 6.6.
   - Decodifica y da `.business(code)` → `AppError.serverBusiness(code, statusCode: httpError.statusCode, technicalMessage: response.message, requestId: response.requestId, raw: response)`. Código visible `S-BE-<code>`, acción `.none`.
   - Decodifica y da `.unknown(raw)` (tipo desconocido, código no catalogado o `999`) → `.unknownServer(raw, statusCode: httpError.statusCode, fallbackRequestId: nil)` → `C-SE-999`, conservando `raw.type`, `raw.code`, `raw.message` y `raw.requestId` en `rawServerError`/logs.
   - Si `APIErrorResponse` no decodifica (fallback 500 `{"message","requestId"}`, 404/405 de routing, HTML de proxy, body vacío) → `C-SE-999` con `origin: .client`, `category: .system`, `code: 999`, `statusCode: httpError.statusCode`, `technicalMessage` con status y snippet del body (máximo 512 bytes, solo logs), `action: .none`. Si el body coincide con `{message?, requestId?}` se puede decodificar un struct local `FallbackErrorPayload` únicamente para guardar `requestId` y `message` en logs; el resultado sigue siendo `C-SE-999` y nunca se muestra el body crudo.
   - Defensa: si llegara `.auth(.unknown)` o `.business(.unknown)` (no ocurre por el filtro de `asServerError()`) se trata como `C-SE-999`.
4. `URLError` (no cancelado) o cualquier `NSError` con dominio `NSURLErrorDomain` (p. ej. los de `URLSession`/PowerSync):
   - `.timedOut` → `C-NE-002` (`timeout`), `underlyingCode: code`.
   - `.notConnectedToInternet`, `.networkConnectionLost`, `.cannotConnectToHost`, `.cannotFindHost`, `.dnsLookupFailed`, `.secureConnectionFailed`, `.dataNotAllowed`, `.internationalRoamingOff` y cualquier otro código → `C-NE-001` (`connectionFailed`), conservando `underlyingCode` y `technicalMessage` con el código/descripción.
   - `ErrorMapper.map` acepta `networkService: NetworkService = .api`; los errores de PowerSync se mapean con `.sync` para guardar el metadato `networkService` y usar el descriptor específico de sincronización (`C-NE-001`/`C-NE-002` con mensaje “La sincronización ha fallado… espera mientras se reintenta automáticamente”).
5. `NetworkError` de `florshop-networking`:
   - `.badURL` → `C-NE-003`.
   - `.invalidResponse` → `C-NE-004`.
   - `.decodingFailed(underlying)` → `C-SE-001`, `technicalMessage` con `String(reflecting: underlying)` (este es el camino real del decoding fallido; se elimina la rama muerta `error is DecodingError` del mapper actual).
   - `.encodingFailed(underlying)` → `C-SE-002`, `technicalMessage` con `String(reflecting: underlying)`.
6. Errores locales: SQLite/archivos, imágenes, validaciones y tokens ya se lanzan como `AppError.clientAuth(...)`/`clientBusiness(...)`/`clientNetwork(...)`/`clientSystem(...)` (`C-BE-001`/`002`/`003`, `C-SE-004`/`005`/`006`/`007`/`008`, `C-AE-001`/`002`), por lo que el paso 2 los devuelve tal cual. Los errores de token locales (token base/scoped/refresh ausente o inválido en Keychain, payload JWT no decodificable) son `C-AE-001` (`sessionMissing`) con acción `.logout`.
7. Cualquier otro `Error` no clasificado (`NSError`, `PowerSyncError`, GRDB, Kingfisher, `DecodingError` local fuera de `NetworkManager`, etc.) → `C-SE-003` (`internalError`), `technicalMessage: String(reflecting: error)`, `action: .none`. Si el catch es intencionalmente silencioso (p. ej. fallback de imagen desde caché), se registra con `AppLogger` como `.silent` o se mantiene el `catch` de log únicamente, sin mostrar alerta.

Ejemplos de casteo esperados:

| Entrada capturada | Decodificación | `AppError` resultante | Acción |
|---|---|---|---|
| `HTTPError(403, {"type":"AE","code":24,"message":"...","requestId":"r1"})` | `.asServerError() == .auth(.permissionDenied)` | `S-AE-024`, `origin .server`, `category .auth`, `requestId "r1"` | `.none` |
| `HTTPError(401, {"type":"AE","code":5,"message":"...","requestId":"r2"})` | `.auth(.scopedTokenExpired)` | `S-AE-005`, `origin .server`, `requestId "r2"` | `.logout` |
| `HTTPError(409, {"type":"BE","code":41,"message":"...","requestId":"r3"})` | `.business(.outOfStock)` | `S-BE-041`, `origin .server`, `requestId "r3"` | `.none` |
| `HTTPError(400, {"type":"BE","code":999})` | `.unknown(raw)` | `C-SE-999`, `origin .client`, `rawServerError` conservado | `.none` |
| `HTTPError(500, {"message":"Internal server error","requestId":"r4"})` | `APIErrorResponse` falla; `FallbackErrorPayload` opcional para logs | `C-SE-999`, `statusCode 500`, `requestId` de log `"r4"` | `.none` |
| `NetworkError.decodingFailed(err)` | directo | `C-SE-001`, `origin .client`, `category .system` | `.none` |
| `URLError(.timedOut)` | directo | `C-NE-002`, `underlyingCode -1001` | `.none` |
| `AppError.clientSystem(.localStorageWriteFailed, ...)` | directo | `C-SE-007`, `origin .client` | `.none` |
| `AppError.clientBusiness(.invalidRequest, userMessage: "El carrito esta vacío", ...)` | directo | `C-BE-001` con `userMessage` "El carrito esta vacío" | `.none` |
| `AppError.clientBusiness(.outOfStock, ...)` | directo | `C-BE-002` | `.none` |

### 6.4 Catálogo final de códigos de cliente iOS

Reemplaza los prototipos `AuthErrorCode`, `BusinessErrorCode`, `NetworkErrorCode` y `SystemErrorCode` (y el protocolo `AppErrorCode` si ya no aporta). Los códigos comunes con `FlorShopWeb` usan la misma numeración para facilitar soporte cruzado; los específicos de iOS continúan desde el siguiente número disponible.

| Código | Case | Cuándo se usa | Acción |
|---|---|---|---|
| `C-AE-001` | `sessionMissing` | Token base/scoped/refresh ausente, corrupto o no decodificable en Keychain; payload JWT local inválido; sesión local no recuperable | `.logout` |
| `C-AE-002` | `authProviderFailed` | Fallo/cancelación no manejada del SDK de Google o `idToken` ausente en cliente | `.none` |
| `C-BE-001` | `invalidRequest` | Validación local, campos incompletos, cantidad inválida, petición mal formada | `.none` |
| `C-BE-002` | `outOfStock` | Stock insuficiente validado localmente (carrito SQLite) | `.none` |
| `C-BE-003` | `customerChangePending` | Pago de deuda de cliente con vuelto pendiente (`CustomerRepository`) | `.none` |
| `C-NE-001` | `connectionFailed` | `URLError` de conexión/servidor no alcanzable | `.none` |
| `C-NE-002` | `timeout` | `URLError.timedOut` | `.none` |
| `C-NE-003` | `badURL` | `NetworkError.badURL` | `.none` |
| `C-NE-004` | `invalidResponse` | `NetworkError.invalidResponse` | `.none` |
| `C-SE-001` | `decodingFailed` | `NetworkError.decodingFailed` (2xx no decodifica) | `.none` |
| `C-SE-002` | `encodingFailed` | `NetworkError.encodingFailed` | `.none` |
| `C-SE-003` | `internalError` | Error local inesperado/no clasificado (`NSError`, PowerSync, Kingfisher, etc.) | `.none` |
| `C-SE-004` | `keychainReadFailed` | `SecItemCopyMatching` falla con `OSStatus` distinto de `errSecItemNotFound` | `.none` |
| `C-SE-005` | `keychainSaveFailed` | `SecItemAdd`/`SecItemUpdate`/`SecItemDelete` fallan al guardar o limpiar tokens | `.none` |
| `C-SE-006` | `localStorageReadFailed` | Lectura/consulta SQLite fallida o entidad local no encontrada | `.none` |
| `C-SE-007` | `localStorageWriteFailed` | Escritura/guardado SQLite o fallo de archivo local | `.none` |
| `C-SE-008` | `imageProcessingFailed` | Conversión/optimización local de imagen fallida | `.none` |
| `C-SE-999` | `unknown` | Envelope desconocido/`999`, fallback HTTP sin envelope, routing/proxy | `.none` |

Títulos y mensajes locales de cliente:

| Código | Título | Mensaje local por defecto |
|---|---|---|
| `C-AE-001` | Sesión requerida | Tu sesión no es válida o ha expirado. Inicia sesión nuevamente. |
| `C-AE-002` | Inicio de sesión | No se pudo iniciar sesión con Google. Inténtalo nuevamente. |
| `C-BE-001` | Solicitud inválida | Los datos enviados no son válidos. Revisa la información e inténtalo de nuevo. |
| `C-BE-002` | Sin stock | No hay stock suficiente para completar la operación. |
| `C-BE-003` | Vuelto pendiente | Quedó un vuelto pendiente para el cliente. |
| `C-NE-001` | Problema de conexión | No pudimos comunicarnos con el servicio. Revisa tu conexión e inténtalo más tarde. |
| `C-NE-002` | Tiempo de espera | El servicio tardó demasiado en responder. Inténtalo más tarde. |
| `C-NE-003` | Solicitud inválida | No se pudo preparar la solicitud al servicio. |
| `C-NE-004` | Respuesta inválida | El servicio devolvió una respuesta no válida. |
| `C-SE-001` | Algo salió mal | No se pudo interpretar la respuesta del servicio. |
| `C-SE-002` | Algo salió mal | No se pudo preparar la información para enviarla. |
| `C-SE-003` | Algo salió mal | Ocurrió un error inesperado en la aplicación. |
| `C-SE-004` | Datos seguros | No pudimos acceder a los datos seguros del dispositivo. Intenta reiniciar la app. |
| `C-SE-005` | Datos seguros | No pudimos guardar los datos seguros del dispositivo. Intenta reiniciar la app. |
| `C-SE-006` | Datos locales | No pudimos leer la información local del dispositivo. Inténtalo de nuevo. |
| `C-SE-007` | Datos locales | No pudimos guardar la información en el dispositivo. Inténtalo de nuevo. |
| `C-SE-008` | Imagen | No se pudo procesar la imagen. Inténtalo con otra imagen. |
| `C-SE-999` | Algo salió mal | No pudimos completar la operación. Si el problema continúa, contacta a soporte indicando el código de referencia. |

- `C-NE-001` y `C-NE-002` con `service: .sync` usan título “Problema de sincronización” y mensaje de fallo con reintento automático; `AppError.networkService` conserva el servicio (`api`/`sync`) para logs y soporte.
- `C-BE-001`, `C-BE-003` y `C-AE-002` aceptan `userMessage` específico cuando el flujo local necesita conservar un texto concreto (validaciones de formulario, monto de vuelto, etc.); el código y la acción no cambian.
- `C-AE-001` solo ejecuta el logout forzado si hay una sesión activa (`SessionContainer` presente). Si ocurre en login/selección/registro (sin sesión activa), se limpian tokens y se muestra la alerta local para no dejar la pantalla sin feedback.

### 6.5 Catálogo de servidor en iOS

`ServerErrorCatalog.swift` extiende los enums de `florshop-dtos` con el descriptor local (título/mensaje) y la acción; los textos se portan de `WebErrorCatalog` para que `FlorShopWeb` e iOS muestren lo mismo para el mismo `S-AE`/`S-BE`. Todos los casos de `ServerAuthErrorCode` (1–25) y `ServerBusinessErrorCode` (1–61) deben quedar cubiertos por `switch` exhaustivo; `unknown` queda fuera del catálogo de servidor.

Acciones de autenticación de servidor:

| Código | Cases | Acción |
|---|---|---|
| `S-AE-001`, `002`, `003` | `baseTokenMissing`, `baseTokenExpired`, `baseTokenInvalid` | `.logout` |
| `S-AE-004`, `005`, `006` | `scopedTokenMissing`, `scopedTokenExpired`, `scopedTokenInvalid` | `.logout` |
| `S-AE-010`, `011`, `012` | `refreshTokenInvalid`, `refreshTokenExpired`, `refreshTokenRevoked` | `.logout` |
| Resto de `S-AE` (incluidos `013`–`025`) | códigos de auth sin acción de sesión automática | `.none` |
| Todos los `S-BE` (1–61) | errores de negocio | `.none` |

Títulos por status/categoría (misma regla que web):

| Status HTTP | Título |
|---|---|
| 400, 422 | Solicitud inválida |
| 401 | Sesión no válida (categoría `auth`) / Acceso no autorizado (otras) |
| 403 | Acceso denegado |
| 404 | Recurso no encontrado |
| 410 | El recurso ya no está disponible |
| 409 | No se pudo completar la operación |
| ≥ 500 | Error del servicio |
| Otro | No se pudo completar la operación |

`statusCode` se toma de `HTTPError.statusCode` (el status real recibido); en errores locales queda `nil`.

### 6.6 Acciones de sesión y refresh

Las acciones se ejecutan en un único punto (`AppErrorHandler`/coordinador de sesión) antes de presentar la alerta; los ViewModels no limpian tokens ni navegan por su cuenta.

- **`.logout`** (todo `S-AE` de sesión: `S-AE-001`/`002`/`003`, `S-AE-004`/`005`/`006`, `S-AE-010`/`011`/`012`, y `C-AE-001` con sesión activa):
  - No existe `.refreshScopedToken`: un `S-AE-005` (`scopedTokenExpired`) se resuelve con logout forzado, igual que el resto de errores de sesión.
  - Limpiar tokens: `TokenManager.clearAll()` limpia `currentToken`, cancela/resetea `refreshTask` y llama a `TokenStore.clearAll()` (borra todos los ítems del servicio del bundle: base, scoped y provider; ignora `errSecItemNotFound`, otros `OSStatus` se loguean/mapean a `C-SE-005`).
  - Limpiar sesión local: `LogOutUseCase`/`SessionRepository` (`LocalSessionManager.clear()`, UserDefaults `"session"`).
  - Desconectar PowerSync si `SessionContainer` está activo y poner `SessionViewModel.sessionContainer = nil` para que `MainView` vuelva a `WelcomeView`/login. El logout manual de `SideMenuView` y el forzado de `AppErrorHandler` pasan ambos por `SessionViewModel.logout()`/`handleForcedLogout()`/`performLogout()`.
  - En logout forzado no se muestra la alerta del error (la navegación al login es la respuesta); se registra en logs con `fullCode` + `requestId` + técnico. Si la sesión no está activa (login/selección/registro), solo se limpian tokens y se muestra la alerta local.
  - `TokenManager.getToken`/`TokenRefreshable.refreshToken` y los `Remote*Manager`/`RemoteSessionManager`/`PostgresConnector` lanzan `AppError.clientAuth(.sessionMissing, ...)` si falta el token o el refresh token, tratado como `C-AE-001`.
- **`C-NE`**: mensaje local, sin limpiar sesión y sin reintento automático ni botón de reintento.
- **`S-BE`**: mensaje local específico, sin acción de sesión.
- **`S-AE` sin acción / `C-SE-003` / `C-SE-999`**: mensaje local; no se muestra `message` técnico ni body crudo.

### 6.7 Cambios en almacenamiento local y errores lanzados localmente

`TokenStore`/`TokenManager`:

- `TokenStore.load`: si `SecItemCopyMatching` devuelve `errSecItemNotFound` → `nil`; otro `OSStatus` → `C-SE-004`; si el `Data` no decodifica `TokenRefreshable` → `C-AE-001` (sesión corrupta). Dejar de imprimir tokens en consola (`print` con `accessToken` se elimina).
- `TokenStore.save`: revisar el `OSStatus` de `SecItemAdd`/`SecItemUpdate` y lanzar `C-SE-005` si falla; `TokenManager.save` deja de usar `try?` y propaga/loguea el fallo.
- `TokenStore.clearAll()` y `TokenManager.clearAll()`. `TokenManager.getToken` si el store devuelve `nil` → `AppError.clientAuth(.sessionMissing...)` (`C-AE-001`).
- `TokenRefreshable.refreshToken()`: `guard let refreshToken` → `C-AE-001`; los errores HTTP/red del endpoint `/auth/refresh` se propagan tal cual para que el mapper los castea (`S-AE-010`/`011`/`012`, `S-AE-005`, `C-NE`, etc.).
- `RemoteSessionManager`/`RemoteCompanyManager`/`RemoteSubsidiaryManager`/`RemoteCustomerManager`/`RemoteEmployeeManager`/`RemoteProductManager`/`RemoteRoleManager`/`RemoteSaleManager`/`PostgresConnector`: guards de token ausente o payload JWT no decodificable → `C-AE-001`.

Errores locales que se reemplazan o reclasifican:

| Origen | Reemplazo final |
|---|---|
| Tokens en `TokenManager`, `TokenRefreshable`, `Remote*Manager`, `RemoteSessionManager`, `PostgresConnector` | `AppError.clientAuth(.sessionMissing, ...)` (`C-AE-001`) |
| `SQLiteCartManager`: stock insuficiente (dos sitios) | `AppError.clientBusiness(.outOfStock, ...)` (`C-BE-002`) |
| `SQLiteCartManager`: cantidad negativa | `AppError.clientBusiness(.invalidRequest, ...)` (`C-BE-001`) |
| `PaymentViewModel`/`InviteEmployeeViewModel`/`EditEmployeeProfileViewModel`: campos incompletos | `AppError.clientBusiness(.invalidRequest, userMessage: <texto actual>, ...)` (`C-BE-001`) |
| `CustomerRepository`: `"El cliente no tiene CIC"` | `AppError.clientBusiness(.invalidRequest, ...)` (`C-BE-001`) |
| `CustomerRepository`: `"Quedo vuelto para el cliente: ..."` | `AppError.clientBusiness(.customerChangePending, userMessage: <texto con monto>, ...)` (`C-BE-003`) |
| `ImageRepository`/`LocalImageFileManager`: conversión/optimización `Data`↔`UIImage` | `AppError.clientSystem(.imageProcessingFailed, ...)` (`C-SE-008`) |
| `LocalImageFileManager`/`ImportProductsUseCase`: fallos de archivo/escritura | `AppError.clientSystem(.localStorageWriteFailed, ...)` (`C-SE-007`) |
| `AddCustomerViewModel`/`AgregarViewModel`: creación fallida | `AppError.clientSystem(.localStorageWriteFailed, ...)` (`C-SE-007`) |
| SQLite/gestores locales: lectura/entidad no encontrada | `AppError.clientSystem(.localStorageReadFailed, ...)` (`C-SE-006`) |
| `NSError` de `SQLiteCustomerManager`/`CartQueries`/`SQLiteCartManager`/`VersionCheckViewModel` y errores no clasificados de PowerSync/Kingfisher | `AppError.clientSystem(.localStorageReadFailed/.internalError...)` o `C-SE-003` (`internalError`) con `technicalMessage` |
| `GoogleSingInButton`: `"No token"` / fallo del SDK | `AppError.clientAuth(.authProviderFailed, ...)` (`C-AE-002`) |

Se eliminan `LocalStorageError.swift`, `BusinessLogicError.swift`, `PresentationError.swift` y `ErrorView.swift`; no quedan errores locales fuera de `AppError`.

### 6.8 Presentación, logs y erratas a eliminar

`AlertPresenting.handle(_:)` delega en `AppErrorHandler.shared.handle(...)` (async), que es el punto central de presentación y acción:
  1. Mapea con `ErrorMapper.map`; si `nil`, retorna.
  2. Loguea con `AppLogger`.
  3. Ejecuta la acción de sesión (`await`): en `.logout` llama a `SessionViewModel.handleForcedLogout()`.
  4. Si corresponde mostrar (acción `.none`, o `.logout` sin sesión activa) y `descriptor.display == .alert`, presenta `AlertInfo` con `tittle: descriptor.title`, `message: appError.userMessage` y botón "Aceptar" que cierra la alerta. Si `.silent`, solo loguea. En logout forzado con sesión activa no presenta alerta. `OverlayViewModel.handle` usa el mismo handler.
  - Los efectos de limpieza de UI (`isLoading = false`, `dismiss()` de la pantalla, apagar loading overlay) se hacen en `defer`/closure de finalización o antes de llamar al handler, no dentro del botón de la alerta.
- Todos los `catch` de acciones explícitas usan `await handle(error)`: `CompanySelectionViewModel`, `SubsidiarySelectionViewModel`, `RegistrationViewModel`, `VersionCheckViewModel`, `ProductViewModel`, `AgregarViewModel`, `CartViewModel`, `PaymentViewModel`, `PaymentCustomerViewModel`, `CustomerViewModel`, `AddCustomerViewModel`, `InviteEmployeeViewModel`, `EditEmployeeProfileViewModel`, `RoleViewModel`, `EditRoleViewModel`, `InvitationViewModel`, `SalesViewModel`, `EmployeeViewModel` y views como `AddProductView`/`EmployeeView`. Los fallos auxiliares/silenciosos (imágenes, refresco de cantidad, use cases que devuelven vacío) usan `AppLogger.log` + `ErrorMapper.map` sin alerta.
- Las alertas de `MainView` (`initialization`, `connectPowerSync` y reconexión) y los fallos de sincronización se presentan con `.alert(alert:alertInfo:)` mediante `SyncViewModel: AlertPresenting`; los errores generales usan `handle(error)` con el `AlertInfo` estándar (“Aceptar”). `MainContendView` conserva `OverlayViewModel` solo para el loading de inicialización. `GoogleSingInButton` sigue usando `OverlayViewModel.handle(error)` para sus errores; en él `endLoading` se ejecuta antes de presentar el error y los errores no-`AppError` del SDK o `idToken` ausente se mapean a `C-AE-002`. `VersionCheckViewModel` ya presenta con `.alert`.
- Fallos de sincronización de PowerSync: `PowerSyncService.observeEvents()` consume `db.currentStatus.asFlow()`, mapea `anyError` (incluidos `NSError` de `NSURLErrorDomain`, `PowerSyncError`, `HTTPError`/`AppError` de `PostgresConnector`) y emite `.failed(AppError)` / `.connected`. `SyncViewModel` conforma `AlertPresenting` y observa el flujo desde `MainContendView` con `.task(id: sessionContainer.session.subsidiaryCic)`, deduplica el fallo activo (no presenta otra alerta mientras siga visible) y lo registra una sola vez con `AppLogger`. Construye un `AlertInfo` con título del descriptor, `userMessage` y un único botón principal “Cerrar sesión” (sin “Aceptar” ni reintento manual) que cierra la alerta y ejecuta el logout; al recobrar la conexión (`connected` sin errores) se retira la alerta automáticamente. La observación se cancela al desaparecer `MainContendView` por logout y limpia alerta/estado.
- `AppLogger` actualiza su formato para incluir: `fullCode` (con origen, p. ej. `[S-AE-005]`), `context`, `statusCode`, `underlyingCode`, `requestId` del backend, `technicalMessage` (privado), y primitivos crudos (`rawType`, `rawCode`, `rawMessage`, `rawRequestId`) cuando exista `rawServerError`. Warning para status < 500/errores de negocio/red; error para 5xx o fallback desconocido.
- No queda en la UI ningún `error.localizedDescription` crudo, ningún `reason`/`message` técnico del backend ni ningún `LazyLocalizedError` que exponga texto de servidor.

### 6.9 Archivos y orden de trabajo

Catálogo plano en `Domain/Errors/` (sin subcarpetas `Core/AE/BE/NE/SE`):

- `AppError.swift` (con `origin`, `category`, `code`, `descriptor`, `action`, `technicalMessage`, `requestId`, `statusCode`, `underlyingCode`, `rawServerError`, `isGenericFallback`, `networkService`).
- `AppErrorAction.swift` (solo `.none` y `.logout`).
- `AppErrorCode.swift` (protocolo común del catálogo cliente).
- `ErrorDescriptor.swift` (con `title`, `userMessage`, `display`, `showsCode`).
- `ErrorDisplayMode.swift`.
- `ErrorMapper.swift` (`HTTPError` → `APIErrorResponse` → `asServerError()`, `URLError`/`NSError` `NSURLErrorDomain`, `NetworkError`, `AppError`, fallback `C-SE-999`).
- `NetworkService.swift` (`api`/`sync`, metadato del servicio que originó el error de red).
- `AppLogger.swift` (formato con `fullCode`, contexto y campos técnicos).
- `AuthErrorCode.swift`, `BusinessErrorCode.swift`, `NetworkErrorCode.swift`, `SystemErrorCode.swift` (catálogo final de cliente por categoría con su descriptor local).
- `ServerErrorCatalog.swift` (extensiones de `ServerAuthErrorCode`/`ServerBusinessErrorCode` con descriptor local, título y acción portados de `WebErrorCatalog`).

Sesión y presentación:

- `Presentation/ErrorHandling/AppErrorHandler.swift` (nuevo; único punto de logging/acción/presentación y registro con `SessionViewModel`).
- `Presentation/Sync/SyncViewModel.swift` (`AlertPresenting`; observa `PowerSyncEvent`, deduplica y presenta la alerta de sincronización con logout).
- `Presentation/ViewModel Protocols/AlertPresenting.swift` (delegación async en `AppErrorHandler`, `descriptor.title`/`userMessage`).
- `Presentation/General Components/Overlays/Model/OverlayCases.swift`, `View/AlertView.swift`, `View/OverlayContainer.swift`, `ViewModel/OverlayViewModel.swift` (alerta con título y `OverlayViewModel.handle`).
- `Presentation/MainView.swift`, `Presentation/SessionView/WelcomeView/Factory/SessionViewModel.swift`, `Presentation/MenuView/View/Components/SideMenuView.swift`, `Presentation/SessionView/WelcomeView/GoogleSingInButton.swift`, `Presentation/VersionCheckView.swift` (logout centralizado y presentación de errores).
- `Dependency Injection/Auth/TokenManager.swift`, `TokenStore.swift`, `TokenRefreshable.swift` (`clearAll`, `OSStatus` → `C-SE-004`/`C-SE-005`/`C-AE-001`, sin `print` de tokens).
- `Data/PersistentStorage/RemoteManager/*`, `RemoteSessionManager.swift`, `PowerSync/PostgresConnector.swift` (tokens no opcionales/`C-AE-001`).
- Managers SQLite, `LocalImageFileManager`, `ImageRepository`, `CustomerRepository`, use cases y ViewModels/Views listados en 6.8 (throws y catches migrados a `AppError`/handler).
- Eliminados: `Data/PersistentStorage/LocalManager/LocalStorageError.swift`, `Domain/BusinessLogicError/BusinessLogicError.swift`, `Presentation/PresentationError/PresentationError.swift` y `Presentation/General Components/Overlays/View/ErrorView.swift`.
- `Flor Shop.xcodeproj/project.xcproj`: grupos `Errors` plano y `Presentation/ErrorHandling`, sin referencias a archivos/carpetas eliminadas.

Orden de trabajo ejecutado: (1) tipos base + catálogo de categorías + `ServerErrorCatalog` + `ErrorMapper`, (2) `TokenStore`/`TokenManager` + `AppErrorHandler`/sesión, (3) `AlertPresenting`/overlays y reemplazo de catches/throws, (4) limpieza de prototipos/archivos y compilación.

### 6.10 Verificación manual al cerrar la etapa

- `S-AE-005` (`scopedTokenExpired`) en una llamada autenticada: logout forzado (sin refresh desde el handler), `TokenManager.clearAll()` + `LocalSessionManager.clear()` + PowerSync desconectado; `MainView` muestra `WelcomeView`.
- `S-AE-001/002/003`, `S-AE-004/005/006` y `S-AE-010/011/012`: logout forzado con el mismo cleanup centralizado; `C-AE-001` con sesión activa también hace logout forzado, y sin sesión activa limpia tokens y muestra alerta.
- `S-BE` (p. ej. `S-BE-041`): alerta con `[S-BE-041]` y mensaje local, sin acción de sesión ni reintento.
- `HTTPError` con envelope desconocido/`999` y fallback 500 sin envelope: `[C-SE-999]` con mensaje genérico y status conservado; logs con `requestId`/primitivos crudos; nunca se muestra el body.
- `URLError(.timedOut)` → `[C-NE-002]`, `URLError` de conexión → `[C-NE-001]`, `NetworkError.decodingFailed` → `[C-SE-001]`, `badURL`/`invalidResponse` → `[C-NE-003]`/`[C-NE-004]`.
- Token ausente/corrupto en Keychain, errores de SQLite/archivos e imágenes: `C-AE-001` / `C-SE-004`–`C-SE-008` con logs y sin `localizedDescription` crudo en alertas.
- Revisar que no queden referencias a `ErrorCategory` local, `.refreshScopedToken`, `LocalStorageError`, `BusinessLogicError`, `PresentationError`, `ErrorView`, `debugDetail` ni `error.localizedDescription` en catches de UI.

## Etapa 7 — Versionado, publicación y pins (al final)

- Solo cuando `florshop-dtos`, `florshop-auth-client` y `florshop-networking` estén estables: publicar nuevas versiones y actualizar los pins remotos en todos los consumidores (`FlorShopCore`, `FlorShopWeb`, iOS). `FlorShopImages` es un servicio independiente y no consume estos paquetes.
- Mientras se trabaja en el workspace, los paquetes locales se usan aunque los `Package.swift` tengan pins remotos; no es necesario bumpear versiones ni tocar pins durante las etapas 1–6.
- El orden de versionado debe respetar dependencias: primero `florshop-dtos`, luego `florshop-auth-client` y `florshop-networking`, y después los servicios.

## Flujo resumido

```text
Backend Vapor (FlorShopCore u otro)
  lanza APIError(.auth/.business) o ServerAuthErrorCode (desde florshop-auth-client)
  -> middleware toma req.id (X-Request-Id o UUID)
  -> elige status por código (tabla centralizada)
  -> responde: status + {type, code, message, requestId} + header X-Request-Id

Error no tipado del backend (config, red/Culqi, DB, desconocido)
  -> middleware responde 500 + {message, requestId} SIN type/code

Cliente (iOS / FlorShopWeb)
  -> florshop-networking: 2xx decodifica normal; no-2xx lanza HTTPError(statusCode, rawBody)
     (no conoce florshop-dtos ni AE/BE)
  -> mapper del cliente decodifica APIErrorResponse desde rawBody con florshop-dtos
  -> asServerError():
       .auth / .business -> AppError con descriptor local [S-AE-005]
       .unknown(APIErrorResponse) o 999 -> descriptor genérico cliente (C-SE-999)
     fallback 500 sin envelope -> error genérico de cliente
  -> logs: message + requestId + primitivos crudos
  -> UI: descriptor local + acción de sesión (logout) o mensaje de negocio; sin reintentos

Cliente falla antes de llegar al backend (red/decoding/local)
  -> URLError / NetworkError.badURL / invalidResponse / decodingFailed / encodingFailed
  -> mapper -> AppError origen C (C-NE / C-SE / C-AE)
  -> UI: descriptor local, sin limpiar sesión salvo error local de auth; sin reintentos
```
