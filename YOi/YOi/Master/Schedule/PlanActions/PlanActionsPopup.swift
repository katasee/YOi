import SwiftUI

struct PlanActionsPopup: View {
    @Bindable var viewModel: PlanActionsViewModel
    let onUpdate: (PlanEvent) -> Void
    let onDelete: (String) -> Void
    let onReplace: ([ShownWindow], PlanEvent) -> Void
    let onDismiss: () -> Void

    var body: some View {
        PopupContainer(onDismiss: onDismiss) { dismiss in
            if viewModel.mode != .confirmReplace {
                SchedulePopupHeader(title: viewModel.title, subtitle: viewModel.subtitle)
            }

            switch viewModel.mode {
            case .actions:
                PlanActionsList(
                    onChangePlan: viewModel.startChangingPlan,
                    onReschedule: viewModel.startRescheduling,
                    onDelete: { delete(then: dismiss) }
                )

                PopupDismissButton(titleKey: "common.action.close", action: dismiss)
            case .changePlan:
                ChoiceChipsEditor(
                    titleKey: "schedule.plan.template",
                    chips: viewModel.templateChips,
                    canSave: viewModel.hasPlanChanged,
                    onToggle: viewModel.selectTemplate,
                    onBack: viewModel.stopChangingPlan,
                    onSave: { savePlan(then: dismiss) }
                ) {
                    OwnPlanRow(plan: $viewModel.ownPlan)
                }
            case .reschedule:
                PlanRescheduleStep(viewModel: viewModel, onConfirm: { reschedule(then: dismiss) })
            case .confirmReplace:
                if let replacement = viewModel.replacement {
                    ReplaceConfirmStep(
                        replacement: replacement,
                        onBack: viewModel.stopConfirmingReplace,
                        onConfirm: { replace(replacement, then: dismiss) }
                    )
                } else {
                    PlanRescheduleStep(viewModel: viewModel, onConfirm: { reschedule(then: dismiss) })
                }
            }
        }
    }

    private func delete(then dismiss: () -> Void) {
        if let planId = viewModel.planId {
            onDelete(planId)
        }

        dismiss()
    }

    private func savePlan(then dismiss: () -> Void) {
        if let plan = viewModel.changedPlan() {
            onUpdate(plan)
        }

        dismiss()
    }

    private func reschedule(then dismiss: () -> Void) {
        if let plan = viewModel.move.movedPlan {
            onUpdate(plan)
        }

        dismiss()
    }

    private func replace(_ replacement: PlanReplacement, then dismiss: () -> Void) {
        guard let plan = viewModel.move.movedPlan else { return }

        onReplace(replacement.windows, plan)
        dismiss()
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            PlanActionsPopup(
                viewModel: SchedulePreviewData.planActions,
                onUpdate: { _ in },
                onDelete: { _ in },
                onReplace: { _, _ in },
                onDismiss: {}
            )
        }
}
#endif
