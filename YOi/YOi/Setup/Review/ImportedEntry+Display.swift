import Foundation

extension ImportedEntry {
    var dayText: String? {
        day.map { "\(DateFormat.weekdayShort.string(from: $0)) \(DateFormat.dayMonthNumeric.string(from: $0))" }
    }

    var timeText: String? {
        time.map(DateFormat.displayTime)
    }

    var summary: String {
        [name, day.map(DateFormat.weekdayDayMonth.string(from:)), timeText]
            .compactMap(\.self)
            .joined(separator: ", ")
    }

    private var day: Date? {
        date.flatMap(DateFormat.date.date(from:))
    }
}
