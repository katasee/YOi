import SwiftUI

struct QuickBookSection: View {
    @Bindable var viewModel: QuickBookViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SchedulePopupHeader(title: String(localized: "schedule.book.title"), subtitle: viewModel.subtitle)

            ClientBookingSection(choice: viewModel.choice, onRegularBooking: viewModel.startRegularBooking)

            SectionLabel(titleKey: "schedule.plan.time")

            TimeWheel(time: $viewModel.time, hours: WorkHours.customHours)
        }
    }
}

#if DEBUG
#Preview {
    QuickBookSection(viewModel: SchedulePreviewData.quickBook)
        .padding()
        .background(Color.card)
}
#endif
