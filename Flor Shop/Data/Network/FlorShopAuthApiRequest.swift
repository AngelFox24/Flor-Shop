import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated enum FlorShopAuthApiRequest: Sendable {
    case auth(provider: AuthProvider, providerToken: String)
    case getCompanies(baseToken: String)
    case getSubsidiaries(companyCic: String, baseToken: String)
    case selectSubsidiary(subsidiaryCic: String, baseToken: String)
    case registerCompany(request: RegisterCompanyRequest, providerToken: String)
    case registerInvitation(request: InvitationRequest, scopedToken: String)
    case getSubsidiaryInvitations(scopedToken: String)
    case revokeInvitations(invitationCic: String, scopedToken: String)
    case refresh(request: RefreshTokenRequest)
    case saveRole(dto: RoleServerDTO, scopedToken: String)
}

nonisolated extension FlorShopAuthApiRequest: NetworkRequest {
    var url: URL? {
        let baseUrl = AppConfig.florShopCoreBaseURL
        let path: String
        switch self {
        case .auth:
            path = "/auth"
        case .getCompanies:
            path = "/company"
        case .getSubsidiaries(let companyCic, _):
            path = "/subsidiary?companyCic=\(companyCic)"
        case .selectSubsidiary(let subsidiaryCic, _):
            path = "/subsidiary/selection?cic=\(subsidiaryCic)"
        case .registerCompany:
            path = "/company/register"
        case .registerInvitation:
            path = "/invitation"
        case .getSubsidiaryInvitations:
            path = "/subsidiary-invitations"
        case .revokeInvitations(let invitationCic, _):
            path = "/invitation/\(invitationCic)/revoke"
        case .refresh:
            path = "/auth/refresh"
        case .saveRole:
            path = "/roles"
        }
        return URL(string: baseUrl + path)
    }
    
    var method: HTTPMethod {
        switch self {
        case .auth, .saveRole, .registerCompany, .registerInvitation, .refresh, .revokeInvitations:
                .post
        case .getCompanies, .getSubsidiaryInvitations, .getSubsidiaries, .selectSubsidiary:
                .get
        }
    }
    
    var headers: [HTTPHeader : String]? {
        var headers: [HTTPHeader: String] = [:]
        headers[.contentType] = ContentType.json.rawValue
        switch self {
        case .auth(_, let providerToken):
            headers[.authorization] = "Bearer \(providerToken)"
        case .getCompanies(let baseToken):
            headers[.baseToken] = baseToken
        case .getSubsidiaries(_, let baseToken):
            headers[.baseToken] = baseToken
        case .selectSubsidiary(_, let baseToken):
            headers[.baseToken] = baseToken
        case .registerCompany(_, let providerToken):
            headers[.authorization] = "Bearer \(providerToken)"
        case .registerInvitation(_, let scopedToken):
            headers[.scopedToken] = scopedToken
        case .getSubsidiaryInvitations(let scopedToken):
            headers[.scopedToken] = scopedToken
        case .revokeInvitations(_, let scopedToken):
            headers[.scopedToken] = scopedToken
        case .saveRole(_, let scopedToken):
            headers[.scopedToken] = scopedToken
        case .refresh:
            headers[.contentType] = ContentType.json.rawValue//TODO: Mejorar esto
        }
        return headers
    }
    
    var parameters: (any Encodable)? {
        switch self {
        case .auth(let provider, _):
            return ["provider": provider]
        case .getCompanies, .getSubsidiaryInvitations, .revokeInvitations:
            return nil
        case .getSubsidiaries:
            return nil
        case .selectSubsidiary:
            return nil
        case .registerCompany(let request, _):
            return request
        case .registerInvitation(let request, _):
            return request
        case .refresh(let request):
            return request
        case .saveRole(let request, _):
            return request
        }
    }
}
