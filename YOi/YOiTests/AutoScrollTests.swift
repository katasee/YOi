import CoreGraphics
import Testing
@testable import YOi

struct AutoScrollTests {
    @Test(arguments: [
        (-50, -10),
        (0, -10),
        (30, -5),
        (60, 0),
        (300, 0),
        (540, 0),
        (570, 5),
        (700, 10),
    ] as [(CGFloat, CGFloat)])
    func step(fingerY: CGFloat, expected: CGFloat) {
        let step = AutoScroll.step(
            fingerY: fingerY,
            viewportHeight: 600,
            zone: 60,
            maxStep: 10
        )

        #expect(step == expected)
    }
}
