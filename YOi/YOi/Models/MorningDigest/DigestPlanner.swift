import Foundation

enum DigestPlanner {
    static let horizonDays = 30

    static func days(
        slots: [Slot],
        plans: [PlanEvent],
        clients: ClientDirectory,
        time: ClockTime,
        now: Date
    ) -> [DigestDay] {
        let dates = horizonDates(time: time, now: now)
        let bookings = slots.compactMap { slot in
            bookingEntry(slot, clients: clients).map { (date: slot.date, entry: $0) }
        }
        let planEntries = plans.map { plan in (date: plan.date, entry: planEntry(plan)) }
        let entriesByDate = Dictionary(grouping: bookings + planEntries, by: \.date)

        return dates.compactMap { date in
            guard let dated = entriesByDate[date] else { return nil }

            return DigestDay(date: date, entries: dated.map(\.entry).sorted { $0.time < $1.time })
        }
    }

    private static func horizonDates(time: ClockTime, now: Date) -> [String] {
        let calendar = DateFormat.calendar
        let today = calendar.startOfDay(for: now)
        let firstOffset = isBeforeDigest(time: time, today: today, now: now) ? 0 : 1

        return (firstOffset..<horizonDays).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today).map(DateFormat.date.string)
        }
    }

    private static func isBeforeDigest(time: ClockTime, today: Date, now: Date) -> Bool {
        guard let fireTime = DateFormat.calendar.date(
            bySettingHour: time.hour,
            minute: time.minute,
            second: 0,
            of: today
        ) else { return false }

        return now < fireTime
    }

    private static func bookingEntry(_ slot: Slot, clients: ClientDirectory) -> DigestEntry? {
        guard let guest = slot.guest else { return nil }

        return DigestEntry(
            time: slot.time,
            kind: .booking(guest: clients.name(for: guest), service: slot.serviceName)
        )
    }

    private static func planEntry(_ plan: PlanEvent) -> DigestEntry {
        DigestEntry(time: plan.startTime, kind: .plan(emoji: plan.emoji, name: plan.name))
    }
}
