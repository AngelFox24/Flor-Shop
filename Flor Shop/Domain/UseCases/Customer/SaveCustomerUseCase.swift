import Foundation

nonisolated protocol SaveCustomerUseCase: Sendable {
    @concurrent func execute(customer: Customer) async throws
}

nonisolated final class SaveCustomerInteractor: SaveCustomerUseCase {
    private let customerRepository: any CustomerRepository
    private let imageRepository: any ImageRepository
    
    init(
        customerRepository: any CustomerRepository,
        imageRepository: any ImageRepository
    ) {
        self.customerRepository = customerRepository
        self.imageRepository = imageRepository
    }
    
    @concurrent func execute(customer: Customer) async throws {
        try await self.customerRepository.save(customer: customer)
    }
}
