import Foundation

extension ExternalEvent {
    func isPast(now: Date) -> Bool {
        guard case .timed(_, let end) = timing,
              let endsAt = DateFormat.dateTime.date(from: "\(date) \(end)")
        else { return false }

        return endsAt <= now
    }
}
