import Foundation

enum BookingBanner: Equatable {
    case one(BookingNotification)
    case several([BookingNotification])

    var title: String {
        switch self {
        case .one: String(localized: "notifications.banner.one")
        case .several(let notifications): String(localized: "notifications.banner.several \(notifications.count)")
        }
    }

    var details: [String] {
        switch self {
        case .one(let notification):
            ["\(notification.clientName), \(notification.serviceName)", notification.whenText]
        case .several(let notifications):
            [notifications.map(\.clientName).joined(separator: ", ")]
        }
    }

    var actionTitle: String {
        switch self {
        case .one: String(localized: "notifications.banner.show")
        case .several: String(localized: "notifications.banner.open")
        }
    }
}
