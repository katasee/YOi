import SwiftUI

struct CalendarRow: View {
    let calendar: ExternalCalendar
    let isSelected: Bool
    let onToggle: () -> Void

    private enum Layout {
        static let dot: CGFloat = 10
        static let name: CGFloat = 15
        static let account: CGFloat = 13
        static let check: CGFloat = 15
        static let textSpacing: CGFloat = 2
    }

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Circle()
                    .fill(Color(hex: calendar.colorHex) ?? .textSecondary)
                    .frame(width: Layout.dot, height: Layout.dot)

                VStack(alignment: .leading, spacing: Layout.textSpacing) {
                    Text(verbatim: calendar.name)
                        .font(.elmsSans(.semiBold, Layout.name))
                        .foregroundStyle(Color.ink)

                    Text(verbatim: calendar.account)
                        .font(.elmsSans(.regular, Layout.account))
                        .foregroundStyle(Color.textSecondary)
                }
                .lineLimit(1)

                Spacer(minLength: 0)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.elmsSans(.semiBold, Layout.check))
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
