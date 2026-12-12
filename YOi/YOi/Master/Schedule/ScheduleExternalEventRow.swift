import SwiftUI

struct ScheduleExternalEventRow: View {
    let item: ExternalEventItem

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(verbatim: item.timeText)
                .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowTime))
                .foregroundStyle(Color.ink)
                .frame(width: ScheduleMetrics.Size.rowTimeWidth, alignment: .leading)

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
                HStack(spacing: ScheduleMetrics.Spacing.externalEventDotSpacing) {
                    Circle()
                        .fill(item.color)
                        .frame(width: ScheduleMetrics.Size.externalEventDot, height: ScheduleMetrics.Size.externalEventDot)

                    Text(verbatim: item.title)
                        .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowName))
                        .foregroundStyle(Color.ink)
                }

                Text(verbatim: item.detailText)
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)
                    .padding(.leading, ScheduleMetrics.Size.externalEventDot + ScheduleMetrics.Spacing.externalEventDotSpacing)
            }
            .lineLimit(1)

            Spacer(minLength: 0)

            Text(verbatim: item.sourceText)
                .font(.elmsSans(.medium, ScheduleMetrics.Size.externalSource))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.bookedRowHeight)
        .background(
            Color.background,
            in: .rect(cornerRadius: ScheduleMetrics.Size.rowCornerRadius)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ScheduleMetrics.Size.rowCornerRadius)
                .strokeBorder(Color.hairline, lineWidth: ScheduleMetrics.Size.rowBorderWidth)
        }
        .opacity(item.isPast ? ScheduleMetrics.Size.pastOpacity : 1)
        .accessibilityElement(children: .combine)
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
