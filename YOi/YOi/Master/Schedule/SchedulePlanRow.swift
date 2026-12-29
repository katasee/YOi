import SwiftUI

struct SchedulePlanRow: View {
    let item: PlanItem
    let onOpenActions: () -> Void

    var body: some View {
        ScheduleLightRow(
            timeText: item.timeText,
            title: item.name,
            detail: "schedule.plan.until \(item.endText)",
            isPast: item.isPast
        ) {
            Text(verbatim: item.emoji)
        }
        .background(Color.background, in: .rect(cornerRadius: ScheduleMetrics.Size.rowCornerRadius))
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
