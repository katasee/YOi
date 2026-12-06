import SwiftUI

struct RegularBookingStep: View {
    @Bindable var viewModel: RegularBookingViewModel
    let onBack: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        PopupScrollContent {
            sections
        }

        HStack {
            PopupDismissButton(titleKey: "common.action.back", action: onBack)

            Spacer()

            CapsuleButton(
                titleKey: "schedule.regular.submit \(viewModel.bookingCount)",
                role: .primary,
                isEnabled: viewModel.canBook,
                action: onConfirm
            )
        }
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SchedulePopupHeader(title: String(localized: "schedule.regular.title"), subtitle: viewModel.subtitle)

            MonthDayPicker(selection: $viewModel.days, conflicts: [:])

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.hoursSpacing) {
                SectionLabel(titleKey: "schedule.fill.hours")

                TimeChipPicker(
                    times: viewModel.times,
                    spacing: ScheduleMetrics.Spacing.hoursSpacing,
                    onToggle: viewModel.toggleTime,
                    onRemoveCustom: viewModel.removeCustomTime,
                    onAddCustom: viewModel.addCustomTime
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: PopupContainerLayout.rowSpacing) {
        RegularBookingStep(viewModel: SchedulePreviewData.regularBooking, onBack: {}, onConfirm: {})
    }
    .padding()
    .background(Color.card)
}
#endif
