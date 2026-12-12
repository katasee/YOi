import Foundation
import Testing
@testable import YOi

struct ExternalEventPastTests {
    @Test(arguments: [("2026-12-15", true), ("2026-12-16", false), ("2026-12-17", false)])
    func allDayEventIsPastOnceItsDayIsOver(date: String, isPast: Bool) {
        #expect(event(date: date, timing: .allDay).isPast(now: now) == isPast)
    }

    @Test(arguments: [("07:30", true), ("08:00", true), ("08:30", false)])
    func timedEventIsPastOnceItEnds(end: String, isPast: Bool) {
        let timing = ExternalEvent.Timing.timed(start: "07:00", end: end)

        #expect(event(date: "2026-12-16", timing: timing).isPast(now: now) == isPast)
    }

    private var now: Date { TestDate.make(2026, 12, 16, 8) }

    private func event(date: String, timing: ExternalEvent.Timing) -> ExternalEvent {
        ExternalEvent(
            id: "x",
            title: "Event",
            date: date,
            timing: timing,
            calendarName: "Home",
            colorHex: "#FF9500",
            source: .iPhone
        )
    }
}
