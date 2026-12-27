struct BookingReference: Equatable, Sendable {
    let notificationId: String
    let clientId: String
    let date: String
    let time: String

    var slotId: String {
        Slot.documentId(date: date, time: time)
    }
}

extension BookingReference {
    init?(userInfo: [AnyHashable: Any]) {
        guard
            let booking = userInfo["booking"] as? [String: Any],
            let notificationId = Self.text("notificationId", in: booking),
            let clientId = Self.text("clientId", in: booking),
            let date = Self.text("date", in: booking),
            let time = Self.text("time", in: booking)
        else { return nil }

        self.init(
            notificationId: notificationId,
            clientId: clientId,
            date: date,
            time: time
        )
    }

    private static func text(_ key: String, in booking: [String: Any]) -> String? {
        guard let text = booking[key] as? String, text.isEmpty == false else { return nil }

        return text
    }
}
