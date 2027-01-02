import SwiftUI

struct CalendarChoiceView: View {
    let model: ImportViewModel
    let source: CalendarSource
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.calendars.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.calendars.title", accentKey: "setup.calendars.accent")
                    .lineLimit(1)
                    .minimumScaleFactor(ImportMetrics.titleScale)
                    .padding(.top, ImportMetrics.Spacing.titleTop)

                Text("setup.calendars.subtitle")
                    .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, ImportMetrics.Spacing.subtitleTop)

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

    private var calendars: [ExternalCalendar] {
        model.calendars(of: source)
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(calendars) { calendar in
                CalendarRow(
                    calendar: calendar,
                    isSelected: model.selectedCalendarIds.contains(calendar.id),
                    onToggle: { model.toggleCalendar(calendar.id) }
                )

                if calendar.id != calendars.last?.id {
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
        source: .google,
        onBack: {},
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
