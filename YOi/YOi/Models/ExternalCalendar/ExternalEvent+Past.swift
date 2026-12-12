import Foundation

extension ExternalEvent {
    func isPast(now: Date) -> Bool {
        switch timing {
        case .allDay:
            return date < DateFormat.date.string(from: now)
        case .timed(_, let end):
            guard let endsAt = DateFormat.dateTime.date(from: "\(date) \(end)") else { return false }

            return endsAt <= now
        }
    }
}
