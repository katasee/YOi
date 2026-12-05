import CoreGraphics
import Testing
@testable import YOi

struct RowDragTests {
    private let frames = [0, 60, 120].map { CGRect(x: 0, y: $0, width: 100, height: 50) }

    @Test func draggingDownPastANeighbour() {
        var drag = rowDrag(from: 0, by: 70)
        let moved = drag.updateTarget()
        let movedAgain = drag.updateTarget()

        #expect(moved)
        #expect(movedAgain == false)
        #expect(drag.target == 1)
        #expect(frames.indices.map(drag.offset(at:)) == [70, -60, 0])
        #expect(drag.landingTranslation == 60)
    }

    @Test func draggingDownPastTwoRows() {
        var drag = rowDrag(from: 0, by: 130)
        let moved = drag.updateTarget()

        #expect(moved)
        #expect(drag.target == 2)
        #expect(frames.indices.map(drag.offset(at:)) == [130, -60, -60])
        #expect(drag.landingTranslation == 120)
    }

    @Test func draggingBackReturnsToTheSource() {
        var drag = rowDrag(from: 0, by: 70)
        _ = drag.updateTarget()
        drag.translation = 0
        let moved = drag.updateTarget()

        #expect(moved)
        #expect(drag.target == 0)
        #expect(frames.indices.map(drag.offset(at:)) == [0, 0, 0])
    }

    @Test func draggingUpPastANeighbour() {
        var drag = rowDrag(from: 2, by: -100)
        let moved = drag.updateTarget()

        #expect(moved)
        #expect(drag.target == 1)
        #expect(frames.indices.map(drag.offset(at:)) == [0, 60, -100])
        #expect(drag.landingTranslation == -60)
    }

    @Test func aSmallMoveKeepsTheRowInPlace() {
        var drag = rowDrag(from: 1, by: 10)
        let moved = drag.updateTarget()

        #expect(moved == false)
        #expect(drag.target == 1)
    }

    private func rowDrag(from source: Int, by translation: CGFloat) -> RowDrag {
        var drag = RowDrag(
            id: "row",
            source: source,
            frames: frames,
            spacing: 10
        )
        drag.translation = translation

        return drag
    }
}
