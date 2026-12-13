import Foundation

extension ExternalEvent {
    static func days(
        id: String,
        title: String,
        start: Date,
        end: Date,
        isAllDay: Bool,
        calendarName: String,
        colorHex: String,
        source: CalendarSource
    ) -> [ExternalEvent] {
        let end = max(start, end)

        return dayStarts(from: start, to: end).map { dayStart in
            let date = DateFormat.date.string(from: dayStart)

            return ExternalEvent(
                id: "\(id)|\(date)",
                title: title,
                date: date,
                timing: isAllDay ? .allDay : timing(on: dayStart, start: start, end: end),
                calendarName: calendarName,
                colorHex: colorHex,
                source: source
            )
        }
    }

    private static func dayStarts(from start: Date, to end: Date) -> [Date] {
        let calendar = DateFormat.calendar
        let lastDay = calendar.startOfDay(for: max(start, end.addingTimeInterval(-1)))
        var day = calendar.startOfDay(for: start)
        var days: [Date] = []

        while day <= lastDay {
            days.append(day)

            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }

            day = next
        }

        return days
    }

    private static func timing(on dayStart: Date, start: Date, end: Date) -> Timing {
        let nextDay = DateFormat.calendar.date(byAdding: .day, value: 1, to: dayStart) ?? end
        let startTime = start > dayStart ? DateFormat.time.string(from: start) : "00:00"
        let endTime = end < nextDay ? DateFormat.time.string(from: end) : "23:59"

        return .timed(start: startTime, end: endTime)
    }
}
