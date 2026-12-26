import Foundation

struct BookingNotificationSections: Equatable {
    let today: [BookingNotification]
    let earlier: [BookingNotification]

    init(_ notifications: [BookingNotification], now: Date) {
        let startOfToday = DateFormat.calendar.startOfDay(for: now)
        let newestFirst = notifications.sorted { $0.createdAt > $1.createdAt }

        today = newestFirst.filter { $0.createdAt >= startOfToday }
        earlier = newestFirst.filter { $0.createdAt < startOfToday }
    }
}
