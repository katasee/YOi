import SwiftUI

struct ScheduleModeSwitch: View {
    @Binding var mode: ScheduleMode
    let canShowPreviousMonth: Bool
    let onPreviousMonth: () -> Void
    let onNextMonth: () -> Void

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.modeSwitchSpacing) {
            if mode == .month {
                RoundIconButton(
                    systemImage: "chevron.left",
                    size: .small,
                    accessibilityLabel: "common.calendar.previousMonth",
                    action: onPreviousMonth
                )
                .disabled(canShowPreviousMonth == false)
            }

            ScheduleTabs(selection: $mode)

            if mode == .month {
                RoundIconButton(
                    systemImage: "chevron.right",
                    size: .small,
                    accessibilityLabel: "common.calendar.nextMonth",
                    action: onNextMonth
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ScheduleMode.month

    ScheduleModeSwitch(
        mode: $mode,
        canShowPreviousMonth: true,
        onPreviousMonth: {},
        onNextMonth: {}
    )
    .padding()
    .background(Color.background)
}
#endif
