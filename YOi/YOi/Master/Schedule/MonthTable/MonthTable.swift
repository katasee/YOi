import Foundation

struct MonthTable {
    let days: [MonthTableDay]
    let columnCount: Int

    init(days: [MonthTableDay]) {
        self.days = days
        columnCount = days.map(\.items.count).max() ?? 0
    }

    static func make(
        month: MonthGrid,
        slots: [Slot],
        plans: [PlanEvent],
        events: [ExternalEvent],
        guestName: (SlotGuest) -> String,
        now: Date,
        currency: Currency
    ) -> MonthTable {
        let todayId = DateFormat.date.string(from: now)
        let slotsByDay = Dictionary(grouping: slots, by: \.date)
        let plansByDay = Dictionary(grouping: plans, by: \.date)
        let eventsByDay = Dictionary(grouping: events, by: \.date)

        let days = month.days.map { date in
            let dayId = DateFormat.date.string(from: date)

            return MonthTableDay(
                id: dayId,
                dateText: DateFormat.dayMonthNumeric.string(from: date),
                weekdayText: DateFormat.weekdayShort.string(from: date).capitalized,
                isToday: dayId == todayId,
                isPast: dayId < todayId,
                startsWeek: date != month.start && MonthGrid.column(of: date) == 0,
                items: ScheduleDayItems.make(
                    day: dayId,
                    slots: slotsByDay[dayId] ?? [],
                    plans: plansByDay[dayId] ?? [],
                    events: eventsByDay[dayId] ?? [],
                    guestName: guestName,
                    now: now,
                    currency: currency
                )
            )
        }

        return MonthTable(days: days)
    }
}
