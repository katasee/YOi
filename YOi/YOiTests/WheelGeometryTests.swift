import Foundation
import Testing
@testable import YOi

struct WheelGeometryTests {
    @Test(arguments: [0, 7, 52], [300.0, 377.5, 504.0])
    func aCenteredRowIsTheOneChosen(row: Int, height: Double) {
        let offset = WheelGeometry.offset(centering: row, in: height)

        #expect(WheelGeometry.row(at: offset, in: height) == row)
    }

    @Test(arguments: [0, 25])
    func theMiddleRowKeepsTheProfession(index: Int) {
        let geometry = WheelGeometry(count: 26)

        #expect(geometry.middleRow(for: index) % 26 == index)
    }
}
