import SwiftUI

struct CalendarsView: View {
    let onOpenSource: (CalendarSource) -> Void

    var body: some View {
        ScrollView {
            CalendarsSection(onOpenSource: onOpenSource)
                .padding(.horizontal, ProfileMetrics.Spacing.horizontalPadding)
                .padding(.top, ProfileMetrics.Spacing.contentTopPadding)
                .padding(.bottom, ProfileMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .inlineTitle(Text("profile.section.calendars"))
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        CalendarsView(onOpenSource: { _ in })
    }
    .environment(DeviceCalendar(repository: FakeDeviceCalendarRepository(access: .granted)))
    .environment(GoogleCalendar(repository: FakeGoogleCalendarRepository(), toastCenter: ToastCenter()))
}
#endif
