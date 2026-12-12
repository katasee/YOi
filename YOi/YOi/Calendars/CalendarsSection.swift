import SwiftUI

#if DEBUG
private struct CalendarSourceRow: View {
    let calendar: CalendarSourceViewModel
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Image(systemName: "calendar")
                    .font(.elmsSans(.medium, ProfileMetrics.Size.rowIcon))
                    .frame(width: ProfileMetrics.Size.rowIconColumn)
                    .foregroundStyle(Color.ink)
                    .accessibilityHidden(true)

                Text(verbatim: calendar.source.name)
                    .font(.elmsSans(.semiBold, CalendarsMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)

                Spacer(minLength: 0)

                Text(verbatim: calendar.statusText)
                    .font(.elmsSans(.regular, CalendarsMetrics.Size.status))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)

                Image(systemName: "chevron.right")
                    .font(.elmsSans(.semiBold, CalendarsMetrics.Size.chevron))
                    .foregroundStyle(Color.textTertiary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

struct CalendarsSection: View {
    @State private var iPhoneCalendar = CalendarSourceViewModel(
        source: .iPhone,
        sampleAccount: nil,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .iPhone }
    )
    @State private var googleCalendar = CalendarSourceViewModel(
        source: .google,
        sampleAccount: CalendarsPreviewData.googleAccount,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .google }
    )
    @State private var openSource: CalendarSource?

    var body: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.calendars")

            VStack(spacing: 0) {
                CalendarSourceRow(calendar: iPhoneCalendar, onOpen: { open(iPhoneCalendar) })

                Color.hairline
                    .frame(height: ProfileMetrics.Size.dividerHeight)

                CalendarSourceRow(calendar: googleCalendar, onOpen: { open(googleCalendar) })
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
        .navigationDestination(item: $openSource) { source in
            CalendarSourceView(viewModel: viewModel(for: source))
        }
    }

    private func open(_ calendar: CalendarSourceViewModel) {
        if calendar.isConnected == false {
            calendar.connect()
        }

        openSource = calendar.source
    }

    private func viewModel(for source: CalendarSource) -> CalendarSourceViewModel {
        switch source {
        case .iPhone: iPhoneCalendar
        case .google: googleCalendar
        }
    }
}

#Preview {
    NavigationStack {
        CalendarsSection()
            .padding()
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Color.background)
    }
}
#endif
