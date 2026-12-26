import Foundation
import UIKit

nonisolated protocol ImageRepository: Sendable {
//    func getImage(url: URL) async throws -> UIImage
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage
    func saveImage(uiImage: UIImage) async throws -> URL
}

nonisolated final class ImageRepositoryImpl: ImageRepository {
    let localManager: any LocalImageManager
    let remoteManager: any RemoteImageManager
    init(
        localManager: any LocalImageManager,
        remoteManager: any RemoteImageManager
    ) {
        self.localManager = localManager
        self.remoteManager = remoteManager
    }
    ///Se reducen y optimizan para ser mostrado en la pantalla sin mucho esfuerzo.
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage {
        return try self.localManager.getOptimizedImage(uiImage: uiImage)
    }
    ///Guarda imágenes que provienen de photos, si tiene premium debe guardar en la nube para que otros lo puedan ver a travéz de una URL
    func saveImage(uiImage: UIImage) async throws -> URL {
        let optimizedImage = try self.localManager.getOptimizedImage(uiImage: uiImage)
        guard let imageData = optimizedImage.jpegData(compressionQuality: 1.0) else {
            throw AppError.clientSystem(.imageProcessingFailed, technicalMessage: "No se puede convertir de UIImage a Data")
        }
        let cloudUrl = try await self.remoteManager.save(imageData: imageData)
        return cloudUrl
    }
}
