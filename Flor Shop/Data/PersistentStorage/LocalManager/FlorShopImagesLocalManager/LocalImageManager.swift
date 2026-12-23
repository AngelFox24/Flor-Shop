import Foundation
import SwiftUI
import FlorShopDTOs

nonisolated protocol LocalImageManager: Sendable {
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage
}

nonisolated final class LocalImageManagerImpl: LocalImageManager {
    let className = "[LocalImageManager]"
    let fileManager: any LocalImageFileManager
    init(
        fileManager: any LocalImageFileManager
    ) {
        self.fileManager = fileManager
    }
    func getOptimizedImage(uiImage: UIImage) throws -> UIImage {
        return try self.fileManager.getEfficientImage(uiImage: uiImage)
    }
}
