import Foundation
import Testing
@testable import YOi

struct ExternalEventDaysTests {
    @Test func sameDayIsOneValue() {
        let days = days(TestDate.make(2026, 12, 4, 10, 30), TestDate.make(2026, 12, 4, 11, 30))

        #expect(days.map(\.date) == ["2026-12-04"])
        #expect(days.map(\.timing) == [.timed(start: "10:30", end: "11:30")])
    }

    @Test func crossingMidnightSplits() {
        let days = days(TestDate.make(2026, 12, 4, 22), TestDate.make(2026, 12, 5, 1))

        #expect(days.map(\.date) == ["2026-12-04", "2026-12-05"])
        #expect(days.map(\.timing) == [.timed(start: "22:00", end: "23:59"), .timed(start: "00:00", end: "01:00")])
    }

    @Test func endingAtMidnightStaysOneDay() {
        let days = days(TestDate.make(2026, 12, 4, 22), TestDate.make(2026, 12, 5))

        #expect(days.map(\.date) == ["2026-12-04"])
        #expect(days.map(\.timing) == [.timed(start: "22:00", end: "23:59")])
    }

    @Test(arguments: [TestDate.make(2026, 12, 7).addingTimeInterval(-1), TestDate.make(2026, 12, 7)])
    func allDayCoversEveryDay(end: Date) {
        let days = days(TestDate.make(2026, 12, 4), end, allDay: true)

        #expect(days.map(\.date) == ["2026-12-04", "2026-12-05", "2026-12-06"])
        #expect(days.allSatisfy { $0.timing == .allDay })
    }

    @Test func idsAreUniquePerDay() {
        let days = days(TestDate.make(2026, 12, 4, 22), TestDate.make(2026, 12, 5, 1))

        #expect(days.map(\.id) == ["base|2026-12-04", "base|2026-12-05"])
    }

    private func days(_ start: Date, _ end: Date, allDay: Bool = false) -> [ExternalEvent] {
        ExternalEvent.days(
            id: "base",
            title: "Event",
            start: start,
            end: end,
            isAllDay: allDay,
            calendarName: "Home",
            colorHex: "#FF9500",
            source: .iPhone
        )
    }
}
