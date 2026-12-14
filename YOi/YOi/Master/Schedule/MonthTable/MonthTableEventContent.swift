import SwiftUI

struct MonthTableEventContent: View {
    let time: Text
    let title: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
            time
                .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellName))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(ScheduleMetrics.Size.monthCellTextScale)

            HStack(spacing: ScheduleMetrics.Spacing.monthCellEventDotSpacing) {
                Circle()
                    .fill(color)
                    .frame(width: ScheduleMetrics.Size.monthCellEventDot, height: ScheduleMetrics.Size.monthCellEventDot)

                Text(verbatim: title)
                    .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellName))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
    }
}

#if DEBUG
#Preview {
    MonthTableEventContent(
        time: Text(verbatim: "10:30–11:30"),
        title: "Стоматолог",
        color: Color(hex: "#039BE5") ?? .accentColor
    )
    .padding()
    .background(Color.background)
}
#endif
