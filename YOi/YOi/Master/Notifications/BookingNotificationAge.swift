import Foundation

enum BookingNotificationAge {
    private static let secondsInMinute: TimeInterval = 60
    private static let secondsInHour: TimeInterval = 3600

    static func text(from createdAt: Date, now: Date) -> String {
        let elapsed = now.timeIntervalSince(createdAt)

        if elapsed < secondsInMinute {
            return String(localized: "notifications.age.now")
        }

        if elapsed < secondsInHour {
            return String(localized: "notifications.age.minutes \(Int(elapsed / secondsInMinute))")
        }

        let today = DateFormat.calendar.startOfDay(for: now)

        if createdAt >= today {
            return String(localized: "notifications.age.hours \(Int(elapsed / secondsInHour))")
        }

        if let yesterday = DateFormat.calendar.date(byAdding: .day, value: -1, to: today), createdAt >= yesterday {
            return String(localized: "notifications.age.yesterday")
        }

        return DateFormat.dayMonthShort.string(from: createdAt)
    }
}
