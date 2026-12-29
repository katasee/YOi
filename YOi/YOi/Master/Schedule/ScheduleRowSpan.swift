import SwiftUI

struct ScheduleRowSpan: View {
    let startText: String?
    let end: LocalizedStringKey

    var body: some View {
        ZStack(alignment: .leading) {
            ScheduleRowTime(text: "")

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
                if let startText {
                    Text(verbatim: startText)
                        .font(.elmsSans(.regular, ScheduleMetrics.Size.rowTime))
                        .foregroundStyle(Color.ink)
                }

                Text(end)
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)
            }
            .fixedSize()
        }
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowSpacing) {
        ScheduleRowSpan(startText: "12:15", end: "schedule.plan.until \("13:00")")
        ScheduleRowSpan(startText: nil, end: "schedule.externalEvent.allDay")
    }
    .padding()
    .background(Color.background)
}
#endif
