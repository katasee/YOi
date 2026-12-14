import Foundation
import Testing
@testable import YOi

struct GoogleCalendarListTests {
    @Test func ownedCalendarMapsToSelectableRow() throws {
        let entry = try entry(##"{"kind":"calendar#calendarListEntry","etag":"\"1\"","id":"kate@gmail.com","summary":"kate@gmail.com","backgroundColor":"#039be5","accessRole":"owner","primary":true}"##)

        #expect(entry.calendar(account: "kate@gmail.com") == ExternalCalendar(id: "kate@gmail.com", name: "kate@gmail.com", account: "kate@gmail.com", colorHex: "#039be5", isOwned: true, source: .google))
    }

    @Test func overrideNameWins() throws {
        let entry = try entry(#"{"id":"family","summary":"Family","summaryOverride":"Сім'я","accessRole":"owner"}"#)

        #expect(entry.calendar(account: "kate@gmail.com").name == "Сім'я")
    }

    @Test func readerCalendarIsNotOwned() throws {
        let entry = try entry(#"{"id":"holidays","summary":"Holidays","accessRole":"reader"}"#)

        #expect(entry.calendar(account: "kate@gmail.com").isOwned == false)
    }

    @Test func missingColourIsEmpty() throws {
        let entry = try entry(#"{"id":"holidays","summary":"Holidays","accessRole":"reader"}"#)

        #expect(entry.calendar(account: "kate@gmail.com").colorHex == "")
    }

    private func entry(_ json: String) throws -> GoogleCalendarList.Entry {
        try JSONDecoder().decode(GoogleCalendarList.Entry.self, from: Data(json.utf8))
    }
}
