import CoreGraphics
import Testing
@testable import YOi

struct RowDragTests {
    private let frames = [0, 60, 120].map { CGRect(x: 0, y: $0, width: 100, height: 50) }

    @Test func draggingDownPastANeighbour() {
        var drag = RowDrag(
            id: "a",
            source: 0,
            frames: frames,
            spacing: 10
        )
        drag.translation = 70
        let moved = drag.updateTarget()
        let movedAgain = drag.updateTarget()

        #expect(moved)
        #expect(movedAgain == false)
        #expect(drag.target == 1)
        #expect(frames.indices.map(drag.offset(at:)) == [70, -60, 0])
        #expect(drag.landingTranslation == 60)
    }

    @Test func draggingUpPastANeighbour() {
        var drag = RowDrag(
            id: "c",
            source: 2,
            frames: frames,
            spacing: 10
        )
        drag.translation = -100
        let moved = drag.updateTarget()

        #expect(moved)
        #expect(drag.target == 1)
        #expect(frames.indices.map(drag.offset(at:)) == [0, 60, -100])
        #expect(drag.landingTranslation == -60)
    }

    @Test func aSmallMoveKeepsTheRowInPlace() {
        var drag = RowDrag(
            id: "b",
            source: 1,
            frames: frames,
            spacing: 10
        )
        drag.translation = 10
        let moved = drag.updateTarget()

        #expect(moved == false)
        #expect(drag.target == 1)
    }
}
