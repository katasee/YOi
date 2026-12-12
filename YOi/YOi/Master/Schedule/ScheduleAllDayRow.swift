import SwiftUI

struct ScheduleAllDayRow: View {
    let item: AllDayEventItem

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.externalEventDotSpacing) {
            Circle()
                .fill(item.color)
                .frame(width: ScheduleMetrics.Size.externalEventDot, height: ScheduleMetrics.Size.externalEventDot)

            HStack(spacing: 0) {
                Text(verbatim: item.title)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.ink)

                Text(verbatim: " · ")
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)

                Text("schedule.externalEvent.allDay")
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)
                    .layoutPriority(1)
            }
            .lineLimit(1)

            Spacer(minLength: 0)

            Text(verbatim: item.sourceText)
                .font(.elmsSans(.medium, ScheduleMetrics.Size.externalSource))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .padding(.vertical, ScheduleMetrics.Spacing.allDayVerticalPadding)
        .frame(maxWidth: .infinity)
        .background(
            Color.background,
            in: .rect(cornerRadius: ScheduleMetrics.Size.allDayCornerRadius)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ScheduleMetrics.Size.allDayCornerRadius)
                .strokeBorder(Color.hairline, lineWidth: ScheduleMetrics.Size.rowBorderWidth)
        }
        .accessibilityElement(children: .combine)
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
