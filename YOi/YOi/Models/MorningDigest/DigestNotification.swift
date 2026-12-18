import Foundation

struct DigestNotification: Equatable, Sendable {
    static let idPrefix = "digest-"

    let id: String
    let fireDate: DateComponents
    let title: String
    let body: String

    init(day: DigestDay, time: ClockTime) {
        id = Self.idPrefix + day.date
        fireDate = Self.components(date: day.date, time: time)
        title = DigestGreeting(date: day.date).title
        body = ([Self.summary(of: day)] + day.entries.map(Self.line)).joined(separator: "\n")
    }

    private static func components(date: String, time: ClockTime) -> DateComponents {
        var components = DateFormat.date.date(from: date).map { day in
            DateFormat.calendar.dateComponents([.year, .month, .day], from: day)
        } ?? DateComponents()
        components.hour = time.hour
        components.minute = time.minute
        return components
    }

    private static func summary(of day: DigestDay) -> String {
        var sentences: [String] = []
        if day.bookingCount > 0 {
            sentences.append(String(localized: "digest.summary.clients \(day.bookingCount)"))
        }
        if day.planCount > 0 {
            sentences.append(String(localized: "digest.summary.plans \(day.planCount)"))
        }
        if let first = day.entries.first {
            sentences.append(String(localized: "digest.summary.start \(DateFormat.displayTime(first.time))"))
        }

        return sentences.joined(separator: " ")
    }

    private static func line(_ entry: DigestEntry) -> String {
        let time = DateFormat.displayTime(entry.time)

        switch entry.kind {
        case .booking(let guest, let service?):
            return "\(time) \(guest) · \(service)"
        case .booking(let guest, nil):
            return "\(time) \(guest)"
        case .plan(let emoji, let name):
            return "\(time) \(emoji) \(name)"
        }
    }
}
