import SwiftUI

struct EntryDayPicker: View {
    @Binding var date: String?

    @State private var week: Date

    init(date: Binding<String?>) {
        _date = date
        _week = State(initialValue: date.wrappedValue.flatMap(DateFormat.date.date(from:)) ?? .now)
    }

    var body: some View {
        VStack(spacing: ReviewMetrics.Spacing.days) {
            HStack {
                RoundIconButton(
                    systemImage: "chevron.left",
                    size: .small,
                    accessibilityLabel: "setup.entry.previousWeek",
                    action: { shiftWeek(by: -1) }
                )

                Text(verbatim: DateFormat.monthYear.string(from: week).capitalized)
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formLabel))
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity)

                RoundIconButton(
                    systemImage: "chevron.right",
                    size: .small,
                    accessibilityLabel: "setup.entry.nextWeek",
                    action: { shiftWeek(by: 1) }
                )
            }

            HStack(spacing: ReviewMetrics.Spacing.days) {
                ForEach(days, id: \.self) { day in
                    WeekDayCell(
                        day: day,
                        isSelected: DateFormat.date.string(from: day) == date,
                        isToday: DateFormat.calendar.isDateInToday(day),
                        action: { select(day) }
                    )
                }
            }
        }
    }

    private var days: [Date] {
        let start = DateFormat.calendar.dateInterval(of: .weekOfYear, for: week)?.start ?? week
        return (0..<7).compactMap { DateFormat.calendar.date(byAdding: .day, value: $0, to: start) }
    }

    private func select(_ day: Date) {
        date = DateFormat.date.string(from: day)
        week = day
    }

    private func shiftWeek(by weeks: Int) {
        week = DateFormat.calendar.date(byAdding: .weekOfYear, value: weeks, to: week) ?? week
    }
}

#if DEBUG
#Preview {
    @Previewable @State var date: String? = "2027-01-08"

    EntryDayPicker(date: $date)
        .padding()
        .background(Color.card)
        .preferredColorScheme(.dark)
}
#endif
