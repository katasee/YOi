import CoreGraphics
import Testing
@testable import YOi

struct ChipDragTests {
    private let bounds = CGSize(width: 300, height: 200)

    @Test func followKeepsTheGrabPointAndStaysInBounds() {
        var drag = ChipDrag(
            id: "a",
            size: CGSize(width: 80, height: 40),
            origin: .zero
        )
        let frame = CGRect(x: 10, y: 10, width: 80, height: 40)

        drag.follow(
            to: CGPoint(x: 30, y: 20),
            frame: frame,
            bounds: bounds
        )

        #expect(drag.grab == CGSize(width: 20, height: 10))
        #expect(drag.origin == CGPoint(x: 10, y: 10))

        drag.follow(
            to: CGPoint(x: 300, y: 300),
            frame: frame,
            bounds: bounds
        )

        #expect(drag.origin == CGPoint(x: 220, y: 160))
    }

    @Test func clampedOriginNeverGoesNegative() {
        let origin = ChipDrag.clampedOrigin(
            CGPoint(x: -5, y: -5),
            size: CGSize(width: 80, height: 40),
            in: bounds
        )

        #expect(origin == .zero)
    }

    @Test func clampedOriginOfAChipWiderThanTheBounds() {
        let origin = ChipDrag.clampedOrigin(
            CGPoint(x: 50, y: 0),
            size: CGSize(width: 400, height: 40),
            in: bounds
        )

        #expect(origin.x == 0)
    }

    @Test func swapTargetFiresOncePerChip() {
        var drag = ChipDrag(
            id: "a",
            size: CGSize(width: 50, height: 50),
            origin: .zero
        )
        let frames = [
            "b": CGRect(x: 0, y: 0, width: 50, height: 50),
            "c": CGRect(x: 60, y: 0, width: 50, height: 50),
        ]

        let entered = drag.swapTarget(at: CGPoint(x: 10, y: 10), in: frames)
        let stayed = drag.swapTarget(at: CGPoint(x: 20, y: 20), in: frames)

        #expect(entered == "b")
        #expect(stayed == nil)
        #expect(drag.didMove)

        let left = drag.swapTarget(at: CGPoint(x: 200, y: 200), in: frames)

        #expect(left == nil)
        #expect(drag.lastTarget == nil)

        let reentered = drag.swapTarget(at: CGPoint(x: 10, y: 10), in: frames)

        #expect(reentered == "b")
    }
}
