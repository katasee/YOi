import SwiftUI

struct CalendarChoiceView: View {
    let model: ImportViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.calendars.progress, onBack: onBack)

                ImportHeading(
                    titleKey: "setup.calendars.title",
                    accentKey: "setup.calendars.accent",
                    subtitleKey: "setup.calendars.subtitle"
                )

                list
                    .padding(.top, ImportMetrics.Spacing.sectionTop)

                ImportNote(textKey: "setup.calendars.note")
                    .padding(.top, ImportMetrics.Spacing.noteTop)
            }
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                action: onContinue
            )
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(model.openedCalendars) { calendar in
                CalendarRow(
                    calendar: calendar,
                    isSelected: model.selectedCalendarIds.contains(calendar.id),
                    onToggle: { model.toggleCalendar(calendar.id) }
                )

                if calendar.id != model.openedCalendars.last?.id {
                    Color.hairline
                        .frame(height: SetupMetrics.Size.outline)
                }
            }
        }
        .padding(.horizontal, ImportMetrics.Spacing.cardPadding)
        .padding(.vertical, ImportMetrics.Spacing.listVertical)
        .importCard(cornerRadius: ImportMetrics.Size.cardCorner)
    }
}

#if DEBUG
#Preview {
    CalendarChoiceView(
        model: .sample,
        onBack: {},
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
