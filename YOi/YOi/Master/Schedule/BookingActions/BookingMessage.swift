import Foundation

enum BookingMessage {
    static func rescheduled(date: String, time: String) -> String {
        String(localized: "schedule.reschedule.message \(day(date)) \(hour(time))")
    }

    static func cancelled(date: String, time: String) -> String {
        String(localized: "schedule.cancel.message \(day(date)) \(hour(time))")
    }

    private static func day(_ date: String) -> String {
        DateFormat.date.date(from: date).map { DateFormat.messageDay.string(from: $0) } ?? date
    }

    private static func hour(_ time: String) -> String {
        DateFormat.time.date(from: time).map { DateFormat.messageTime.string(from: $0) } ?? time
    }
}
