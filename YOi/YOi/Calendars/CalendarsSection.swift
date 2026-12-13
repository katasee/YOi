import SwiftUI

private struct CalendarSourceRow: View {
    let name: String
    let statusText: String
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Image(systemName: "calendar")
                    .font(.elmsSans(.medium, ProfileMetrics.Size.rowIcon))
                    .frame(width: ProfileMetrics.Size.rowIconColumn)
                    .foregroundStyle(Color.ink)

                Text(verbatim: name)
                    .font(.elmsSans(.semiBold, CalendarsMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)

                Spacer(minLength: 0)

                Text(verbatim: statusText)
                    .font(.elmsSans(.regular, CalendarsMetrics.Size.status))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)

                Image(systemName: "chevron.right")
                    .font(.elmsSans(.semiBold, CalendarsMetrics.Size.chevron))
                    .foregroundStyle(Color.textTertiary)
            }
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

struct CalendarsSection: View {
    @Environment(DeviceCalendar.self) private var deviceCalendar
    @Environment(\.openURL) private var openURL
    @State private var openSource: CalendarSource?

    #if DEBUG
    @State private var googleCalendar = CalendarSourceViewModel(
        source: .google,
        sampleAccount: CalendarsPreviewData.googleAccount,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .google }
    )
    #endif

    var body: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.calendars")

            VStack(spacing: 0) {
                row(deviceCalendar, onOpen: openDeviceCalendar)

                #if DEBUG
                Color.hairline
                    .frame(height: ProfileMetrics.Size.dividerHeight)

                row(googleCalendar, onOpen: openGoogleCalendar)
                #endif
            }
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)

            Text("profile.calendars.footer")
                .font(.elmsSans(.regular, CalendarsMetrics.Size.footer))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
        }
        .navigationDestination(item: $openSource, destination: destination)
    }

    private func row(_ control: some CalendarSourceControl, onOpen: @escaping () -> Void) -> some View {
        CalendarSourceRow(name: control.source.name, statusText: control.statusText, onOpen: onOpen)
    }

    @ViewBuilder
    private func destination(_ source: CalendarSource) -> some View {
        switch source {
        case .iPhone:
            CalendarSourceView(control: deviceCalendar)
        case .google:
            #if DEBUG
            CalendarSourceView(control: googleCalendar)
            #else
            EmptyView()
            #endif
        }
    }

    private func openDeviceCalendar() {
        switch deviceCalendar.status {
        case .connected:
            openSource = .iPhone
        case .denied:
            if let url = URL(string: UIApplication.openSettingsURLString) {
                openURL(url)
            }
        case .disconnected:
            Task { @MainActor in
                if await deviceCalendar.connect() {
                    openSource = .iPhone
                }
            }
        }
    }

    #if DEBUG
    private func openGoogleCalendar() {
        if googleCalendar.isConnected == false {
            googleCalendar.connect()
        }

        openSource = .google
    }
    #endif
}

#if DEBUG
#Preview {
    NavigationStack {
        CalendarsSection()
            .padding()
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Color.background)
    }
    .environment(
        DeviceCalendar(
            repository: FakeDeviceCalendarRepository(
                access: .granted,
                calendars: CalendarsPreviewData.calendars.filter { $0.source == .iPhone }
            )
        )
    )
}
#endif
