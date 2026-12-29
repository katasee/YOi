import SwiftUI

struct ScheduleAllDayRow: View {
    let item: AllDayEventItem

    var body: some View {
        ScheduleLightRow(
            timeText: "",
            title: item.title,
            detail: "schedule.externalEvent.allDay",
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
        ForEach(CalendarsPreviewData.allDayItems) { item in
            ScheduleAllDayRow(item: item)
        }
    }
    .padding()
    .background(Color.background)
}
#endif
