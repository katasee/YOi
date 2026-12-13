import SwiftUI

struct CalendarUnavailableLine: View {
    let source: CalendarSource

    private let mark = ConflictMark(.overlap)

    var body: some View {
        ConflictLine(
            text: String(localized: "schedule.externalEvent.unavailable \(source.name)"),
            mark: mark
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ScheduleMetrics.Spacing.conflictPadding)
        .background(mark.softColor, in: .rect(cornerRadius: ScheduleMetrics.Size.conflictCornerRadius))
    }
}

#if DEBUG
#Preview {
    VStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
        ForEach(CalendarSource.allCases) { source in
            CalendarUnavailableLine(source: source)
        }
    }
    .padding()
    .background(Color.background)
}
#endif
