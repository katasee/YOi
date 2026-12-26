import Foundation

struct RefusalNotice: Equatable {
    static let listLimit = 5

    let title: String
    let message: String

    init(_ changes: [RefusedChange]) {
        let sorted = changes.sorted { ($0.date, $0.time) < ($1.date, $1.time) }

        guard sorted.count == 1, let change = sorted.first else {
            title = String(localized: "refusal.list.title")
            message = Self.listMessage(sorted)
            return
        }

        title = Self.title(for: change.kind)
        message = Self.message(for: change)
    }

    private static func title(for kind: RefusedChange.Kind) -> String {
        switch kind {
        case .delete: String(localized: "refusal.delete.title")
        case .book: String(localized: "refusal.book.title")
        case .move: String(localized: "refusal.move.title")
        }
    }

    private static func message(for change: RefusedChange) -> String {
        let when = moment(date: change.date, time: change.time)

        return switch change.kind {
        case .delete: String(localized: "refusal.delete.message \(when)")
        case .book: String(localized: "refusal.book.message \(when)")
        case .move(let window):
            String(localized: "refusal.move.message \(when) \(Self.moment(date: window.date, time: window.time))")
        }
    }

    private static func listMessage(_ changes: [RefusedChange]) -> String {
        var rows = changes.prefix(listLimit).map(row)

        if changes.count > listLimit {
            rows.append(String(localized: "refusal.list.more \(changes.count - listLimit)"))
        }

        return [
            String(localized: "refusal.list.intro"),
            rows.joined(separator: "\n"),
            String(localized: "refusal.list.outro")
        ].joined(separator: "\n\n")
    }

    private static func row(_ change: RefusedChange) -> String {
        let when = moment(date: change.date, time: change.time)

        return switch change.kind {
        case .delete: String(localized: "refusal.list.delete \(when)")
        case .book: String(localized: "refusal.list.book \(when)")
        case .move: String(localized: "refusal.list.move \(when)")
        }
    }

    private static func moment(date: String, time: String) -> String {
        let day = DateFormat.date
            .date(from: date)
            .map(DateFormat.dayMonth.string(from:)) ?? date

        return "\(day), \(DateFormat.displayTime(time))"
    }
}
