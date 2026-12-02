import SwiftUI

struct MonthTableDivider: View {
    let axis: Axis

    var body: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(
                width: axis == .vertical ? ScheduleMetrics.Size.monthDivider : nil,
                height: axis == .horizontal ? ScheduleMetrics.Size.monthDivider : nil
            )
    }
}
