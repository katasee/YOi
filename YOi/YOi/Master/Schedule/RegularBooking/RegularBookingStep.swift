import SwiftUI

struct RegularBookingStep: View {
    @Bindable var viewModel: RegularBookingViewModel
    let onBack: () -> Void
    let onCutPlans: (WindowReplacement, AddedNotice?) -> AddedNotice?
    let onDone: (AddedNotice?) -> Void

    var body: some View {
        Group {
            if let replacement = viewModel.replacement, viewModel.isConfirmingReplace {
                ReplaceConfirmStep(
                    replacement: replacement,
                    onBack: viewModel.stopConfirmingReplace,
                    onConfirm: { replace(replacement) }
                )
            } else {
                form
            }
        }
        .animation(PopupContainerLayout.fade, value: viewModel.conflictNotice)
        .animation(PopupContainerLayout.fade, value: viewModel.isConfirmingReplace)
    }

    @ViewBuilder
    private var form: some View {
        PopupScrollContent {
            sections
        }

        if let notice = viewModel.conflictNotice {
            ConflictNoticeView(notice: notice)
        }

        actions
    }

    private var actions: some View {
        HStack {
            PopupDismissButton(titleKey: "common.action.back", action: onBack)

            Spacer()

            if viewModel.replacement != nil {
                ReplaceButton(action: viewModel.startConfirmingReplace)
            } else {
                CapsuleButton(
                    titleKey: "schedule.regular.submit \(viewModel.bookingCount)",
                    role: .primary,
                    isEnabled: viewModel.canBook,
                    action: book
                )
            }
        }
    }

    private func book() {
        onDone(viewModel.book())
    }

    private func replace(_ replacement: RegularReplacement) {
        let notice = viewModel.bookReplacing()

        onDone(replacement.plans.map { onCutPlans($0, notice) } ?? notice)
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SchedulePopupHeader(title: String(localized: "schedule.regular.title"), subtitle: viewModel.subtitle)

            MonthDayPicker(selection: $viewModel.days, conflicts: viewModel.dayConflicts)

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
        RegularBookingStep(
            viewModel: SchedulePreviewData.regularBooking,
            onBack: {},
            onCutPlans: { _, notice in notice },
            onDone: { _ in }
        )
    }
    .padding()
    .background(Color.card)
}
#endif
