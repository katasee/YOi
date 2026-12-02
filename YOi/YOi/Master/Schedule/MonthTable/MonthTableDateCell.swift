import SwiftUI

struct MonthTableDateCell: View {
    let day: MonthTableDay

    var body: some View {
        VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
            date

            Text(verbatim: day.weekdayText)
                .font(.elmsSans(.medium, ScheduleMetrics.Size.monthWeekday))
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.vertical, ScheduleMetrics.Spacing.monthDateVerticalPadding)
        .frame(
            width: ScheduleMetrics.Size.monthDateColumnWidth,
            alignment: .leading
        )
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.leading, ScheduleMetrics.Spacing.horizontalPadding)
        .background(Color.background)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.hairline)
                .frame(width: 1)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var date: some View {
        let text = Text(verbatim: day.dateText)
            .font(.elmsSans(.semiBold, ScheduleMetrics.Size.monthDate))

        if day.isToday {
            text
                .foregroundStyle(Color.wine)
                .padding(.horizontal, ScheduleMetrics.Spacing.monthTodayHorizontalPadding)
                .padding(.vertical, ScheduleMetrics.Spacing.monthTodayVerticalPadding)
                .overlay {
                    RoundedRectangle(cornerRadius: ScheduleMetrics.Size.monthTodayCornerRadius)
                        .strokeBorder(Color.wine, lineWidth: ScheduleMetrics.Size.todayRing)
                }
                .padding(.leading, -ScheduleMetrics.Spacing.monthTodayHorizontalPadding)
        } else {
            text
                .foregroundStyle(day.isPast ? Color.textSecondary : Color.ink)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        ForEach(SchedulePreviewData.monthTableAroundToday) { day in
            MonthTableDateCell(day: day)
        }
    }
    .background(Color.background)
}
#endif
