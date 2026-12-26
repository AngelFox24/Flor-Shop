import Foundation
import FlorShopDTOs
import FlorShopNetworking

nonisolated protocol RemoteImageManager: Sendable {
    func save(imageData: Data) async throws -> URL
}

nonisolated final class RemoteImageManagerImpl: RemoteImageManager {
    func save(imageData: Data) async throws -> URL {
        let request = FlorShopImagesApiRequest.saveImage(image: ImageServerDTO(imageData: imageData))
        let image: ImageClientDTO = try await NetworkManager.shared.perform(request, decodeTo: ImageClientDTO.self)
        guard let url = URL(string: image.imageURL) else {
            throw AppError.clientNetwork(.invalidResponse, technicalMessage: "[RemoteImageManagerImpl] bad image url: \(image.imageURL)")
        }
        return url
    }
}
