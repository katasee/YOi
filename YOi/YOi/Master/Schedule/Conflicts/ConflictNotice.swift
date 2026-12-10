import Foundation

enum ConflictSubject {
    case window
    case plan
}

struct ConflictEntry: Identifiable, Equatable {
    let id: String
    let text: String
}

extension ConflictEntry {
    init(_ conflict: WindowConflict, subject: ConflictSubject) {
        let window = conflict.window
        let plan = conflict.plan
        let day = Self.dayText(window.date)
        let time = DateFormat.displayTime(window.time)
        let planTitle = "\(plan.emoji) \(plan.name)"
        let planStart = DateFormat.displayTime(plan.startTime)

        id = "\(window.date)_\(window.time)_\(plan.id ?? plan.startTime)"

        switch (subject, conflict.level, window.isBooked) {
        case (.window, .overlap, _):
            text = String(localized: "schedule.conflict.overlapLine \(day) \(time) \(planTitle)")
        case (.window, .near, _):
            text = String(localized: "schedule.conflict.nearLine \(day) \(time) \(planTitle) \(planStart)")
        case (.plan, .overlap, false):
            text = String(localized: "schedule.conflict.windowLine \(day) \(time)")
        case (.plan, .overlap, true):
            text = String(localized: "schedule.conflict.bookingLine \(day) \(time)")
        case (.plan, .near, false):
            text = String(localized: "schedule.conflict.nearWindowLine \(day) \(time)")
        case (.plan, .near, true):
            text = String(localized: "schedule.conflict.nearBookingLine \(day) \(time)")
        }
    }

    init(taken slot: Slot, guestName: String) {
        let day = Self.dayText(slot.date)
        let time = DateFormat.displayTime(slot.time)

        id = "taken_\(Slot.documentId(date: slot.date, time: slot.time))"
        text = String(localized: "schedule.regular.taken \(day) \(time) \(guestName)")
    }

    init(replaced slot: Slot, guestName: String) {
        let day = Self.dayText(slot.date)
        let time = DateFormat.displayTime(slot.time)

        id = "replaced_\(Slot.documentId(date: slot.date, time: slot.time))"
        text = String(localized: "schedule.regular.replacedLine \(day) \(time) \(guestName)")
    }

    private static func dayText(_ date: String) -> String {
        DateFormat.date
            .date(from: date)
            .map(DateFormat.dayMonthNumeric.string(from:)) ?? date
    }
}

enum ConflictNotice: Equatable {
    case overlap(ConflictEntry)
    case near([ConflictEntry])
    case taken([ConflictEntry])

    init?(_ conflicts: [WindowConflict], subject: ConflictSubject) {
        if let overlap = conflicts.first(where: { $0.level == .overlap }) {
            self = .overlap(ConflictEntry(overlap, subject: subject))
        } else if conflicts.isEmpty == false {
            self = .near(conflicts.map { ConflictEntry($0, subject: subject) })
        } else {
            return nil
        }
    }

    var level: PlanConflict {
        switch self {
        case .overlap, .taken: .overlap
        case .near: .near
        }
    }

    var blocksConfirm: Bool {
        level == .overlap
    }

    var mark: ConflictMark {
        ConflictMark(level)
    }
}
