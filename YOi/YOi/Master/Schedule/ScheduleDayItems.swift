import Foundation

enum ScheduleDayItems {
    private enum Order: Int {
        case slot
        case plan
        case externalEvent
    }

    static func make(
        day: String,
        slots: [Slot],
        plans: [PlanEvent],
        events: [ExternalEvent],
        guestName: (SlotGuest) -> String,
        now: Date,
        currency: Currency
    ) -> [ScheduleItem] {
        let daySlots = slots.filter { $0.date == day }
        let dayPlans = plans.filter { $0.date == day }
        let conflicts = WindowConflict.worstLevels(
            WindowConflict.find(windows: daySlots, plans: dayPlans, now: now),
            by: { Slot.documentId(date: $0.window.date, time: $0.window.time) }
        )

        let slotRows = daySlots
            .map { slot in
                (
                    key: (slot.time, Order.slot.rawValue, slot.id ?? ""),
                    item: ScheduleItem.slot(
                        SlotItem(
                            slot: slot,
                            guestName: slot.guest.map(guestName) ?? "",
                            conflict: conflicts[Slot.documentId(date: slot.date, time: slot.time)],
                            now: now,
                            currency: currency
                        )
                    )
                )
            }

        let planRows = dayPlans
            .map { plan in
                (
                    key: (plan.startTime, Order.plan.rawValue, plan.id ?? ""),
                    item: ScheduleItem.plan(PlanItem(plan: plan, now: now))
                )
            }

        let eventRows = events
            .filter { $0.date == day }
            .map { event in
                let (time, item) = row(for: event, now: now)

                return (key: (time, Order.externalEvent.rawValue, event.id), item: item)
            }

        return (slotRows + planRows + eventRows)
            .sorted { $0.key < $1.key }
            .map(\.item)
    }

    private static func row(for event: ExternalEvent, now: Date) -> (time: String, item: ScheduleItem) {
        switch event.timing {
        case .allDay:
            ("", .allDayEvent(AllDayEventItem(event: event, now: now)))
        case .timed(let start, let end):
            (
                start,
                .externalEvent(
                    ExternalEventItem(
                        event: event,
                        start: start,
                        end: end,
                        now: now
                    )
                )
            )
        }
    }
}
