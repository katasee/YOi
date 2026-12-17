import Foundation

struct GoogleEventList: Decodable {
    struct Time: Decodable {
        let date: String?
        let dateTime: String?
    }

    struct Attendee: Decodable {
        private enum CodingKeys: String, CodingKey {
            case isSelf = "self"
            case responseStatus
        }

        let isSelf: Bool?
        let responseStatus: String?
    }

    struct Entry: Decodable {
        let id: String
        let status: String?
        let summary: String?
        let start: Time?
        let end: Time?
        let attendees: [Attendee]?
    }

    let items: [Entry]?
    let nextPageToken: String?
}

private extension GoogleEventList.Time {
    var instant: Date? {
        if let dateTime {
            return try? Date(dateTime, strategy: .iso8601)
        }

        return date.flatMap(DateFormat.date.date(from:))
    }
}

extension GoogleEventList.Entry {
    func events(in calendar: ExternalCalendar) -> [ExternalEvent] {
        guard isShown, let start = start?.instant, let end = end?.instant else { return [] }

        return ExternalEvent.days(
            id: "\(calendar.id)|\(id)",
            title: summary ?? "",
            start: start,
            end: end,
            isAllDay: self.start?.dateTime == nil,
            calendarName: calendar.name,
            colorHex: calendar.colorHex,
            source: .google
        )
    }

    private var isShown: Bool {
        guard status != "cancelled" else { return false }

        let me = attendees?.first { $0.isSelf == true }
        return me?.responseStatus != "declined"
    }
}
