import Foundation

#if DEBUG
enum NotificationPreviewData {
    static func notifications(now: Date) -> [BookingNotification] {
        [
            notification("olena", "Олена", "Стрижка", daysAhead: 1, time: "14:00", minutesAgo: 5, isSeen: false, now: now),
            notification("taras", "Тарас", "Борода", daysAhead: 2, time: "11:00", minutesAgo: 120, isSeen: false, now: now),
            notification("iryna", "Ірина", "Фарбування", daysAhead: 4, time: "10:00", minutesAgo: 240, isSeen: false, now: now),
            notification("andrii", "Андрій", "Стрижка", daysAhead: 0, time: "15:00", minutesAgo: 1440, isSeen: true, now: now),
            notification("maria", "Марія", "Фарбування", daysAhead: 0, time: "10:00", minutesAgo: 5760, isSeen: true, now: now)
        ]
    }

    private static func notification(
        _ id: String,
        _ clientName: String,
        _ serviceName: String,
        daysAhead: Int,
        time: String,
        minutesAgo: Int,
        isSeen: Bool,
        now: Date
    ) -> BookingNotification {
        let day = DateFormat.calendar.date(byAdding: .day, value: daysAhead, to: now) ?? now

        return BookingNotification(
            id: id,
            clientId: id,
            clientName: clientName,
            serviceName: serviceName,
            date: DateFormat.date.string(from: day),
            time: time,
            createdAt: now.addingTimeInterval(-Double(minutesAgo) * 60),
            isSeen: isSeen
        )
    }
}
#endif
