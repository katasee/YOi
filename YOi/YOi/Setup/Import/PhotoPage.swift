import ImageIO
import UIKit
import UniformTypeIdentifiers

struct PhotoPage: Identifiable, Sendable {
    let id: UUID
    let jpeg: Data
    let preview: UIImage
}

extension PhotoPage {
    private static let jpegSide = 2000
    private static let previewSide = 1000
    private static let jpegQuality: CGFloat = 0.8

    @concurrent
    static func make(from data: Data) async -> PhotoPage? {
        guard
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let page = scaled(source, to: jpegSide),
            let preview = scaled(source, to: previewSide),
            let jpeg = jpegData(page)
        else { return nil }

        return PhotoPage(
            id: UUID(),
            jpeg: jpeg,
            preview: UIImage(cgImage: preview)
        )
    }

    @concurrent
    static func make(from photo: UIImage) async -> PhotoPage? {
        guard let data = photo.jpegData(compressionQuality: 1) else { return nil }

        return await make(from: data)
    }

    private static func scaled(_ source: CGImageSource, to side: Int) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: side
        ]

        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private static func jpegData(_ image: CGImage) -> Data? {
        let data = NSMutableData()

        guard let destination = CGImageDestinationCreateWithData(
            data,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else { return nil }

        let options = [kCGImageDestinationLossyCompressionQuality: jpegQuality]
        CGImageDestinationAddImage(destination, image, options as CFDictionary)

        return CGImageDestinationFinalize(destination) ? data as Data : nil
    }
}
