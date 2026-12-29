import SwiftUI

struct ScheduleHeader<Trailing: View>: View {
    let monthTitle: String
    let onOpenMonth: () -> Void
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.headerSpacing) {
            ScheduleMonthButton(title: monthTitle, action: onOpenMonth)

            trailing
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.headerHorizontalPadding)
        .padding(.top, ScheduleMetrics.Spacing.headerTopPadding)
    }
}

#if DEBUG
#Preview {
    ScheduleHeader(monthTitle: "Листопад 2026", onOpenMonth: {}) {
        RoundIconButton(
            systemImage: "paperplane",
            accessibilityLabel: "schedule.action.sendSchedule",
            action: {}
        )

        RoundIconButton(
            systemImage: "calendar.badge.plus",
            accessibilityLabel: "schedule.action.addSlots",
            action: {}
        )
    }
    .background(Color.background)
}
#endif
