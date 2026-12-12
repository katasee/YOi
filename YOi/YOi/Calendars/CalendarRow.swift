import SwiftUI

struct CalendarRow: View {
    let calendar: ExternalCalendar
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Circle()
                    .fill(Color(hex: calendar.colorHex) ?? .textSecondary)
                    .frame(width: CalendarsMetrics.Size.calendarDot, height: CalendarsMetrics.Size.calendarDot)

                VStack(alignment: .leading, spacing: CalendarsMetrics.Spacing.rowTextSpacing) {
                    Text(verbatim: calendar.name)
                        .font(.elmsSans(.semiBold, CalendarsMetrics.Size.rowTitle))
                        .foregroundStyle(Color.ink)

                    Text(verbatim: calendar.account)
                        .font(.elmsSans(.regular, CalendarsMetrics.Size.rowSubtitle))
                        .foregroundStyle(Color.textSecondary)
                }
                .lineLimit(1)

                Spacer(minLength: 0)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.elmsSans(.semiBold, CalendarsMetrics.Size.check))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        ForEach(CalendarsPreviewData.calendars) { calendar in
            CalendarRow(calendar: calendar, isSelected: calendar.isOwned, onToggle: {})
        }
    }
    .padding()
    .background(Color.background)
}
#endif
