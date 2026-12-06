import Foundation
import FlorShopDTOs

extension CompanyResponseDTO: @retroactive Equatable {
    public static func == (lhs: CompanyResponseDTO, rhs: CompanyResponseDTO) -> Bool {
        return lhs.company_cic == rhs.company_cic &&
               lhs.name == rhs.name &&
               lhs.is_company_owner == rhs.is_company_owner
    }
}

extension CompanyResponseDTO: @retroactive Identifiable {
    public var id: String {
        return self.company_cic
    }
}

extension CompanyResponseDTO: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(company_cic)
    }
}

extension SubsidiaryResponseDTO: @retroactive Equatable {
    public static func == (lhs: SubsidiaryResponseDTO, rhs: SubsidiaryResponseDTO) -> Bool {
        return lhs.name == rhs.name &&
        lhs.subsidiary_cic == rhs.subsidiary_cic &&
        lhs.role_cic == rhs.role_cic
    }
}

extension SubsidiaryResponseDTO: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(subsidiary_cic)
    }
}

extension SubsidiaryResponseDTO: @retroactive Identifiable {
    public var id: String {
        return self.subsidiary_cic
    }
}
extension RoleClientDTO {
    public var description: String { self.roleName }
}

extension RoleClientDTO: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(roleCic)
    }
}
extension PermissionClientDTO: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(permissionCic)
    }
}

extension RoleClientDTO: Listable {
    var id: String {
        self.roleCic
    }
    
    var name: String {
        self.roleName
    }
}
