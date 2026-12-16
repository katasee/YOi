import Foundation
import Testing
@testable import YOi

struct GoogleEventListTests {
    private var calendar: ExternalCalendar {
        ExternalCalendar(id: "kate", name: "Kate", account: "kate@gmail.com", colorHex: "#039BE5", isOwned: true, source: .google)
    }

    @Test func timedEventIsOneDay() throws {
        let entry = try decode(#"{"id":"e1","summary":"Dentist","start":{"dateTime":"2026-12-16T10:00:00+01:00"},"end":{"dateTime":"2026-12-16T11:30:00+01:00"}}"#)
        let expected = ExternalEvent.days(
            id: "kate|e1",
            title: "Dentist",
            start: try Date("2026-12-16T09:00:00Z", strategy: .iso8601),
            end: try Date("2026-12-16T10:30:00Z", strategy: .iso8601),
            isAllDay: false,
            calendarName: "Kate",
            colorHex: "#039BE5",
            source: .google
        )

        let events = entry.events(in: calendar)

        #expect(events == expected)
        #expect(events.count == 1)
        #expect(events.first?.id.hasPrefix("kate|e1|") == true)
    }

    @Test func allDayEndIsExclusive() throws {
        let entry = try decode(#"{"id":"e1","summary":"Trip","start":{"date":"2026-12-16"},"end":{"date":"2026-12-18"}}"#)

        let events = entry.events(in: calendar)

        #expect(events.map(\.date) == ["2026-12-16", "2026-12-17"])
        #expect(events.allSatisfy { $0.timing == .allDay })
    }

    @Test func cancelledIsHidden() throws {
        let entry = try decode(#"{"id":"e1","status":"cancelled","start":{"date":"2026-12-16"},"end":{"date":"2026-12-17"}}"#)

        #expect(entry.events(in: calendar).isEmpty)
    }

    @Test func declinedInvitationIsHidden() throws {
        let declined = try decode(#"{"id":"e1","start":{"date":"2026-12-16"},"end":{"date":"2026-12-17"},"attendees":[{"self":true,"responseStatus":"declined"}]}"#)
        let othersDeclined = try decode(#"{"id":"e2","start":{"date":"2026-12-16"},"end":{"date":"2026-12-17"},"attendees":[{"responseStatus":"declined"},{"self":true,"responseStatus":"accepted"}]}"#)

        #expect(declined.events(in: calendar).isEmpty)
        #expect(othersDeclined.events(in: calendar).count == 1)
    }

    @Test func untitledEventHasEmptyTitle() throws {
        let entry = try decode(#"{"id":"e1","start":{"date":"2026-12-16"},"end":{"date":"2026-12-17"}}"#)

        #expect(entry.events(in: calendar).map(\.title) == [""])
    }

    private func decode(_ json: String) throws -> GoogleEventList.Entry {
        try JSONDecoder().decode(GoogleEventList.Entry.self, from: Data(json.utf8))
    }
}
