import Foundation

struct WheelGeometry {
    private static let radius: CGFloat = 300
    private static let edgeAngle: CGFloat = 1.06
    private static let copies = 41

    static let rowHeight: CGFloat = 56

    let count: Int

    var rows: Range<Int> {
        0..<count * Self.copies
    }

    func middleRow(for index: Int) -> Int {
        count * (Self.copies / 2) + index
    }

    static func offset(centering row: Int, in height: CGFloat) -> CGFloat {
        (CGFloat(row) + 0.5) * rowHeight - height / 2
    }

    static func row(at offset: CGFloat, in height: CGFloat) -> Int {
        Int(((offset + height / 2) / rowHeight).rounded(.down))
    }

    struct Look {
        let shift: CGFloat
        let scale: CGSize
        let opacity: Double
    }

    static func look(at distance: CGFloat) -> Look {
        let angle = distance / radius

        guard abs(angle) < edgeAngle else {
            return Look(
                shift: 0,
                scale: CGSize(width: 1, height: 1),
                opacity: 0
            )
        }

        return Look(
            shift: radius * sin(angle) - distance,
            scale: CGSize(width: 0.62 + 0.38 * cos(angle), height: cos(angle)),
            opacity: abs(distance) < rowHeight / 2 ? 1 : max(0, 0.7 - 0.66 * abs(angle))
        )
    }
}
