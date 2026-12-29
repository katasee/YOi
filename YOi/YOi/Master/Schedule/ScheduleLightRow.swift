import SwiftUI

struct ScheduleLightRow<Icon: View>: View {
    let timeText: String
    let title: String
    let detail: LocalizedStringKey
    let isPast: Bool
    @ViewBuilder let icon: Icon

    var body: some View {
        HStack(spacing: 0) {
            ScheduleRowTime(text: timeText, isProminent: false)

            icon
                .font(.elmsSans(.medium, ScheduleMetrics.Size.lightRowIcon))
                .frame(width: ScheduleMetrics.Size.lightRowIconColumn, alignment: .leading)

            HStack(spacing: 0) {
                Text(verbatim: title)

                Text(verbatim: ", ")
                    .fixedSize()

                Text(detail)
                    .fixedSize()
            }
            .font(.elmsSans(.medium, ScheduleMetrics.Size.rowName))
            .foregroundStyle(Color.textSecondary)
            .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.lightRowHeight)
        .opacity(isPast ? ScheduleMetrics.Size.pastOpacity : 1)
    }
}

#if DEBUG
#Preview {
    ScheduleLightRow(
        timeText: "12:15",
        title: "Обід з дуже довгою назвою, яка не вміщається",
        detail: "schedule.plan.until \("13:00")",
        isPast: false
    ) {
        Text(verbatim: "🍽️")
    }
    .padding()
    .background(Color.background)
}
#endif
