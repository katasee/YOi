import SwiftUI

struct WheelSnapping: ScrollTargetBehavior {
    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let height = context.containerSize.height
        let row = WheelGeometry.row(at: target.rect.minY, in: height)

        target.rect.origin.y = WheelGeometry.offset(centering: row, in: height)
    }
}
