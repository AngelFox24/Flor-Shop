import Foundation
import SwiftUI

nonisolated protocol SaveImageUseCase: Sendable {
    @concurrent func execute(uiImage: UIImage) async throws -> URL
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage
}

nonisolated final class SaveImageInteractor: SaveImageUseCase {
    private let imageRepository: any ImageRepository
    
    init(imageRepository: any ImageRepository) {
        self.imageRepository = imageRepository
    }
    @concurrent func execute(uiImage: UIImage) async throws -> URL {
        return try await self.imageRepository.saveImage(uiImage: uiImage)
    }
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage {
        try self.imageRepository.getOptimizedImage(uiImage: uiImage)
    }
}
