import FlorShopDTOs

nonisolated extension RegisterCompanyRequest {
    init?(from registerStuff: RegisterStuffs, provider: AuthProvider) {
        self = .init(
            company: registerStuff.company.toCompanyDTO(),
            subsidiary: registerStuff.subsidiary.toSubsidiaryDTO()
        )
    }
}
