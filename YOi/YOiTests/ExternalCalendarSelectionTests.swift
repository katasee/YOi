import Testing
@testable import YOi

struct ExternalCalendarSelectionTests {
    @Test func defaultSelectionKeepsOnlyOwnedCalendars() {
        let calendars = [
            calendar("home", isOwned: true),
            calendar("family", isOwned: true),
            calendar("birthdays", isOwned: false),
        ]

        #expect(calendars.defaultSelection == ["home", "family"])
    }

    @Test func defaultSelectionOfNoCalendarsIsEmpty() {
        #expect([ExternalCalendar]().defaultSelection.isEmpty)
    }

    private func calendar(_ id: String, isOwned: Bool) -> ExternalCalendar {
        ExternalCalendar(
            id: id,
            name: "Name",
            account: "iCloud",
            colorHex: "#4285F4",
            isOwned: isOwned,
            source: .iPhone
        )
    }
}
