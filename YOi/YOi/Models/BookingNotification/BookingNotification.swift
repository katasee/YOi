import Foundation

struct BookingNotification: Identifiable, Equatable {
    static let keptDays = 30

    let id: String
    let clientId: String
    let clientName: String
    let serviceName: String
    let date: String
    let time: String
    let createdAt: Date
    var isSeen: Bool

    var reference: BookingReference {
        BookingReference(
            notificationId: id,
            clientId: clientId,
            date: date,
            time: time
        )
    }

    static func historyStart(now: Date) -> Date {
        DateFormat.calendar.date(byAdding: .day, value: -keptDays, to: now) ?? now
    }
}
