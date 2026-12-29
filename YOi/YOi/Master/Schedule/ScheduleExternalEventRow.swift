import SwiftUI

struct ScheduleExternalEventRow: View {
    let item: ExternalEventItem

    var body: some View {
        ScheduleLightRow(
            timeText: item.timeText,
            title: item.title,
            detail: "schedule.plan.until \(item.endText)",
            note: item.originText,
            isPast: item.isPast
        ) {
            Image(systemName: "calendar")
                .foregroundStyle(item.color)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
        ForEach(CalendarsPreviewData.eventItems) { item in
            ScheduleExternalEventRow(item: item)
        }
    }
    .padding()
    .background(Color.background)
}
#endif
