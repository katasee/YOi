import SwiftUI

struct SchedulePlanRow: View {
    let item: PlanItem
    let onOpenActions: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            ScheduleRowTime(text: item.timeText)

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
                Text(verbatim: item.title)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowName))
                    .foregroundStyle(Color.ink)

                Text("schedule.plan.until \(item.endText)")
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)
            }
            .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.bookedRowHeight)
        .cardSurface(padding: 0, cornerRadius: ScheduleMetrics.Size.rowCornerRadius)
        .opacity(item.isPast ? ScheduleMetrics.Size.pastOpacity : 1)
        .contentShape(.rect(cornerRadius: ScheduleMetrics.Size.rowCornerRadius))
        .onTapGesture(perform: onOpenActions)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
        ForEach(SchedulePreviewData.planItems) { item in
            SchedulePlanRow(item: item, onOpenActions: {})
        }
    }
    .padding()
    .background(Color.background)
}
#endif
