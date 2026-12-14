import Foundation
import Testing
@testable import YOi

struct MonthTableTests {
    @Test func eventLandsOnItsDay() {
        let table = make(events: [event("dentist", date: "2026-12-16")])

        #expect(items(on: "2026-12-16", in: table) == ["dentist"])
        #expect(table.days.filter { $0.id != "2026-12-16" }.allSatisfy { $0.items.isEmpty })
    }

    @Test func allDayEventComesFirst() {
        let table = make(
            slots: [slot("2026-12-16", "10:00")],
            events: [event("trip", date: "2026-12-16", timing: .allDay)]
        )

        #expect(items(on: "2026-12-16", in: table) == ["trip", "slot-10:00"])
    }

    @Test func eventsWidenTheTable() {
        let table = make(
            slots: [slot("2026-12-16", "10:00")],
            events: [
                event("dentist", date: "2026-12-16"),
                event("trip", date: "2026-12-16", timing: .allDay),
            ]
        )

        #expect(table.columnCount == 3)
    }

    @Test func eventOutsideTheMonthIsLeftOut() {
        let table = make(events: [event("dentist", date: "2027-01-02")])

        #expect(table.days.allSatisfy { $0.items.isEmpty })
        #expect(table.columnCount == 0)
    }

    @Test func eventCellKnowsItsEnd() {
        let table = make(events: [event("dentist", date: "2026-12-16")])
        let day = table.days.first { $0.id == "2026-12-16" }

        guard case .externalEvent(let item) = day?.items.first else {
            Issue.record("No event cell on 2026-12-16")
            return
        }

        #expect(item.endText == DateFormat.displayTime("11:30"))
    }

    private var now: Date { TestDate.make(2026, 12, 10, 12) }

    private func make(slots: [Slot] = [], events: [ExternalEvent] = []) -> MonthTable {
        MonthTable.make(
            month: MonthGrid(containing: now),
            slots: slots,
            plans: [],
            events: events,
            guestName: { _ in "" },
            now: now,
            currency: .pln
        )
    }

    private func items(on day: String, in table: MonthTable) -> [String] {
        table.days.first { $0.id == day }?.items.map(\.id) ?? []
    }

    private func slot(_ date: String, _ time: String) -> Slot {
        Slot(id: "slot-\(time)", date: date, time: time)
    }

    private func event(
        _ id: String,
        date: String,
        timing: ExternalEvent.Timing = .timed(start: "10:30", end: "11:30")
    ) -> ExternalEvent {
        ExternalEvent(
            id: id,
            title: "Event",
            date: date,
            timing: timing,
            calendarName: "Home",
            colorHex: "#FF9500",
            source: .iPhone
        )
    }
}
