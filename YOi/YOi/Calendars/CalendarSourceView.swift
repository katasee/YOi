import SwiftUI

struct CalendarSourceView<Control: CalendarSourceControl>: View {
    let control: Control

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionSpacing) {
                accountSection
                calendarsSection
                disconnectCard
            }
            .padding(.horizontal, ProfileMetrics.Spacing.horizontalPadding)
            .padding(.top, ProfileMetrics.Spacing.contentTopPadding)
            .padding(.bottom, ProfileMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(verbatim: control.source.name)
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        if let account = control.account {
            section("calendars.section.account") {
                Text(verbatim: account)
                    .font(.elmsSans(.semiBold, CalendarsMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: ProfileMetrics.Size.rowMinHeight,
                        alignment: .leading
                    )
            }
        }
    }

    private var calendarsSection: some View {
        section("calendars.section.calendars") {
            ForEach(control.calendars) { calendar in
                if calendar.id != control.calendars.first?.id {
                    divider
                }

                CalendarRow(
                    calendar: calendar,
                    isSelected: control.isSelected(calendar.id),
                    onToggle: { control.toggle(calendar.id) }
                )
            }
        }
    }

    private var disconnectCard: some View {
        card {
            ProfileActionRow(
                titleKey: "calendars.action.disconnect",
                systemImage: "xmark.circle",
                tint: .destructive,
                action: disconnect
            )
        }
    }

    private func section(
        _ titleKey: LocalizedStringKey,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: titleKey)

            card(content: content)
        }
    }

    private func card(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
    }

    private var divider: some View {
        Color.hairline
            .frame(height: ProfileMetrics.Size.dividerHeight)
    }

    private func disconnect() {
        control.disconnect()
        dismiss()
    }
}

#if DEBUG
#Preview {
    @Previewable @State var control = GoogleCalendar(
        repository: FakeGoogleCalendarRepository(
            session: CalendarsPreviewData.googleAccount,
            calendars: CalendarsPreviewData.calendars.filter { $0.source == .google }
        ),
        toastCenter: ToastCenter()
    )

    NavigationStack {
        CalendarSourceView(control: control)
    }
    .task {
        await control.refresh()
    }
}
#endif
