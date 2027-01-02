import Testing
import UIKit
@testable import YOi

struct PhotoPageTests {
    @Test func aCameraPhotoIsScaledDownAndStaysUpright() async throws {
        let sideways = try #require(makePhoto(width: 3000, height: 1500).cgImage)
        let photo = UIImage(
            cgImage: sideways,
            scale: 1,
            orientation: .right
        )

        let page = try #require(await PhotoPage.make(from: photo))
        let sent = try #require(UIImage(data: page.jpeg))

        #expect(sent.size == CGSize(width: 1000, height: 2000))
        #expect(page.preview.size == CGSize(width: 500, height: 1000))
    }

    @Test func aFileThatIsNotAPhotoGivesNoPage() async {
        let page = await PhotoPage.make(from: Data("notes".utf8))

        #expect(page == nil)
    }

    private func makePhoto(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        return UIGraphicsImageRenderer(
            size: CGSize(width: width, height: height),
            format: format
        ).image { context in
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }
}
