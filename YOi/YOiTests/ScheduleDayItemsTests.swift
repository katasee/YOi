import Foundation
import Testing
@testable import YOi

struct ScheduleDayItemsTests {
    @Test func allDayEventComesBeforeMidnightWindow() {
        let items = make(slots: [slot("00:00")], events: [event("trip", .allDay)])

        #expect(items.map(\.kind) == ["allDayEvent", "slot"])
    }

    @Test func sameMinuteKeepsSlotPlanEventOrder() {
        let items = make(
            slots: [slot("10:00")],
            plans: [plan("10:00", "11:00")],
            events: [event("dentist", .timed(start: "10:00", end: "11:30"))]
        )

        #expect(items.map(\.kind) == ["slot", "plan", "externalEvent"])
    }

    @Test func eventsOfOtherDaysAreLeftOut() {
        let items = make(events: [event("x", .allDay, date: "2026-12-17")])

        #expect(items.isEmpty)
    }

    @Test(arguments: ["", "  ", "\n"])
    func blankTitleReadsAsUntitled(_ title: String) {
        let items = make(events: [event("x", .timed(start: "09:00", end: "10:00"), title: title)])

        #expect(externalEvent(items.first)?.title == String(localized: "schedule.externalEvent.untitled"))
    }

    @Test func titleIsTrimmed() {
        let items = make(events: [event("x", .allDay, title: "  Dentist\n")])

        #expect(allDayEvent(items.first)?.title == "Dentist")
    }

    @Test func eventEndedBeforeNowIsPast() {
        let items = make(events: [
            event("early", .timed(start: "07:00", end: "07:30")),
            event("late", .timed(start: "07:30", end: "08:30")),
        ])

        #expect(items.compactMap(externalEvent).map(\.isPast) == [true, false])
    }

    @Test func allDayRowNamesOnlyItsSource() {
        let items = make(events: [event("x", .allDay, source: .google)])

        #expect(allDayEvent(items.first)?.originText == CalendarSource.google.name)
    }

    @Test func timedRowNamesItsCalendarAndSource() {
        let items = make(events: [event("x", .timed(start: "09:00", end: "10:00"), source: .google)])

        #expect(externalEvent(items.first)?.originText == "Home · \(CalendarSource.google.name)")
    }

    @Test func calendarNamedByItsEmailShowsOnlyTheSource() {
        let items = make(events: [
            event("x", .timed(start: "09:00", end: "10:00"), calendarName: "kate@gmail.com", source: .google),
        ])

        #expect(externalEvent(items.first)?.originText == CalendarSource.google.name)
    }

    @Test func bookingKeepsThePriceApartFromTheService() {
        let booking = booking(serviceName: "Manicure", servicePrice: 120)

        #expect(booking?.serviceText == "Manicure")
        #expect(booking?.priceText == ServiceFormat.price(120, currency: .pln))
    }

    @Test func bookingWithoutAServiceHasNoPrice() {
        let booking = booking(serviceName: nil, servicePrice: nil)

        #expect(booking?.serviceText == String(localized: "service.none"))
        #expect(booking?.priceText == nil)
    }

    private let day = "2026-12-16"

    private var now: Date { TestDate.make(2026, 12, 16, 8) }

    private func make(
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        events: [ExternalEvent] = []
    ) -> [ScheduleItem] {
        ScheduleDayItems.make(
            day: day,
            slots: slots,
            plans: plans,
            events: events,
            guestName: { _ in "" },
            now: now,
            currency: .pln
        )
    }

    private func slot(_ time: String) -> Slot {
        Slot(id: "slot-\(time)", date: day, time: time)
    }

    private func booking(serviceName: String?, servicePrice: Int?) -> SlotBookingItem? {
        let booked = Slot(
            id: "booked",
            date: day,
            time: "11:00",
            clientId: "anna",
            serviceName: serviceName,
            servicePrice: servicePrice
        )

        guard case .slot(let item) = make(slots: [booked]).first else { return nil }

        return item.booking
    }

    private func plan(_ start: String, _ end: String) -> PlanEvent {
        PlanEvent(
            id: "plan-\(start)",
            date: day,
            startTime: start,
            endTime: end,
            emoji: "🦷",
            name: "Plan"
        )
    }

    private func event(
        _ id: String,
        _ timing: ExternalEvent.Timing,
        title: String = "Event",
        date: String? = nil,
        calendarName: String = "Home",
        source: CalendarSource = .iPhone
    ) -> ExternalEvent {
        ExternalEvent(
            id: id,
            title: title,
            date: date ?? day,
            timing: timing,
            calendarName: calendarName,
            colorHex: "#FF9500",
            source: source
        )
    }

    private func externalEvent(_ item: ScheduleItem?) -> ExternalEventItem? {
        guard case .externalEvent(let event) = item else { return nil }

        return event
    }

    private func allDayEvent(_ item: ScheduleItem?) -> AllDayEventItem? {
        guard case .allDayEvent(let event) = item else { return nil }

        return event
    }
}

private extension ScheduleItem {
    var kind: String {
        switch self {
        case .slot: "slot"
        case .plan: "plan"
        case .externalEvent: "externalEvent"
        case .allDayEvent: "allDayEvent"
        }
    }
}
