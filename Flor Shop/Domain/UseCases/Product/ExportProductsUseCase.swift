import Foundation
import UniformTypeIdentifiers

nonisolated protocol ExportProductsUseCase: Sendable {
    @concurrent func execute(url: URL) async
}

nonisolated final class ExportProductsInteractor: ExportProductsUseCase {
    private let productRepository: any ProductRepository
    
    init(productRepository: any ProductRepository) {
        self.productRepository = productRepository
    }
    
    @concurrent func execute(url: URL) async {
        print("Creando CSV")
        await createCSVFile(at: url)
    }

    @concurrent private func createCSVFile(at url: URL) async {
        let header = "Id,URL,Nombre,Precio,Costo,Activo,Cantidad,TipoUnidad\n"
        do {
            // Crear el archivo y escribir el encabezado
            try header.write(to: url, atomically: true, encoding: .utf8)
            
            // Abrir el archivo para escritura
            if let fileHandle = FileHandle(forWritingAtPath: url.path) {
                // Posicionarse al final del archivo
                fileHandle.seekToEndOfFile()
                
                // Data a escribir (simulando un gran dataset)
                var products: [Product]
                var page: Int = 1
                products = try await self.productRepository.getProducts(seachText: "", primaryOrder: .nameAsc, filterAttribute: .allProducts, page: page, pageSize: 50)
                print("Reciviendo primer lote: \(products.count)")
                while !products.isEmpty {
                    print("Iterando")
                    // Escribir cada fila en el archivo
                    for product in products {
                        let idProduct = product.id.description
                        var imageURL: String = product.imageUrl ?? ""
                        imageURL = imageURL.replacingOccurrences(of: "\\r\\n|\\n|\\r", with: "", options: .regularExpression)
                        imageURL = imageURL.replacingOccurrences(of: "\\s", with: "", options: .regularExpression)
                        imageURL = imageURL.replacingOccurrences(of: "\\s", with: "", options: .regularExpression)
                        imageURL = "\"" + imageURL + "\""
                        let nombre = "\"" + product.name + "\""
                        let precio = product.unitPrice.soles
                        let costo = product.unitCost.soles
                        let activo = product.active
                        let cantidad = product.qty
                        let tipoUnidad = product.unitType.description
                        let line = "\(idProduct),\(imageURL),\(nombre),\(precio),\(costo),\(activo),\(cantidad),\(tipoUnidad)\n"
                        if let rowData = line.data(using: .utf8) {
                            fileHandle.write(rowData)
                        }
                    }
                    // Agregar mas productos
                    page += 1
                    products = try await self.productRepository.getProducts(seachText: "", primaryOrder: .nameAsc, filterAttribute: .allProducts, page: page, pageSize: 50)
                }
                // Cerrar el archivo
                print("Cerrando Archivo")
                fileHandle.closeFile()
            }
        } catch {
            if let appError = ErrorMapper.map(error, function: #function) {
                AppLogger.log(appError, context: "ExportProductsInteractor.createCSVFile")
            }
        }
    }

}
