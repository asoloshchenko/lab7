import Foundation
import UIKit

enum ImageStore {
    enum ImageError: LocalizedError {
        case invalidData
        case encodingFailed

        var errorDescription: String? {
            switch self {
            case .invalidData: "Не удалось прочитать изображение."
            case .encodingFailed: "Не удалось сохранить изображение."
            }
        }
    }

    static func url(for name: String) -> URL {
        directory.appendingPathComponent(name)
    }

    static func save(_ data: Data) throws -> String {
        guard let image = UIImage(data: data) else {
            throw ImageError.invalidData
        }

        let resized = resize(image, maxSide: 1600)
        guard let jpeg = resized.jpegData(compressionQuality: 0.8) else {
            throw ImageError.encodingFailed
        }

        let name = UUID().uuidString + ".jpg"
        try jpeg.write(to: url(for: name), options: .atomic)
        return name
    }

    static func delete(_ name: String?) {
        guard let name else { return }
        try? FileManager.default.removeItem(at: url(for: name))
    }

    private static var directory: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = base.appendingPathComponent("Images", isDirectory: true)

        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }

        return directory
    }

    private static func resize(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let side = max(image.size.width, image.size.height)
        guard side > maxSide else { return image }

        let scale = maxSide / side
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1

        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
