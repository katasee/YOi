import SwiftUI

struct CalendarSourceView: View {
    let viewModel: CalendarSourceViewModel

    @Environment(\.dismiss) private var dismiss

    private enum Layout {
        static let account: CGFloat = 15
    }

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
                Text(verbatim: viewModel.source.name)
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        if let account = viewModel.account {
            section("calendars.section.account") {
                Text(verbatim: account)
                    .font(.elmsSans(.semiBold, Layout.account))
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
            ForEach(viewModel.calendars) { calendar in
                if calendar.id != viewModel.calendars.first?.id {
                    divider
                }

                CalendarRow(
                    calendar: calendar,
                    isSelected: viewModel.isSelected(calendar.id),
                    onToggle: { viewModel.toggle(calendar.id) }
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
        viewModel.disconnect()
        dismiss()
    }
}

#if DEBUG
#Preview {
    let viewModel = CalendarSourceViewModel(
        source: .google,
        sampleAccount: CalendarsPreviewData.googleAccount,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .google }
    )
    viewModel.connect()

    return NavigationStack {
        CalendarSourceView(viewModel: viewModel)
    }
}
#endif
