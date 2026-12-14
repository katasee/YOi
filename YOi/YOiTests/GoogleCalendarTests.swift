import Foundation
import Testing
@testable import YOi

@MainActor
struct GoogleCalendarTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let toastCenter = ToastCenter()

    @Test func connectSelectsOwnedCalendars() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected)
        #expect(calendar.account == "kate@gmail.com")
        #expect(calendar.statusText == "kate@gmail.com")
        #expect(calendar.selectedIds == ["kate", "family"])
        #expect(calendar.calendars.count == 3)
    }

    @Test func cancelledConnectStaysDisconnected() async {
        let repository = makeRepository()
        repository.connectEmail = nil
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected == false)
        #expect(calendar.account == nil)
        #expect(calendar.statusText == String(localized: "calendars.status.disconnected"))
        #expect(toastCenter.message == nil)
    }

    @Test func missingScopesShowsItsToast() async {
        let repository = makeRepository()
        repository.connectError = .missingScopes
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected == false)
        #expect(calendar.account == nil)
        #expect(toastCenter.message?.text == String(localized: "calendars.failure.scopes"))
    }

    @Test func failedListRollsConnectBack() async {
        let repository = makeRepository()
        repository.failsCalendars = true
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected == false)
        #expect(calendar.account == nil)
        #expect(repository.disconnectCount == 1)
        #expect(toastCenter.message?.text == String(localized: "calendars.failure.connect"))
    }

    @Test func restoreKeepsSavedSelection() async {
        let repository = makeRepository()
        let first = makeCalendar(repository)
        _ = await first.connect()
        first.toggle("family")

        let relaunched = makeCalendar(repository)
        await relaunched.restore()

        #expect(relaunched.account == "kate@gmail.com")
        #expect(relaunched.selectedIds == ["kate"])
        #expect(relaunched.calendars.count == 3)
    }

    @Test func failedRestoreKeepsNothingAndRevokesNothing() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)

        await calendar.restore()

        #expect(calendar.account == nil)
        #expect(calendar.calendars.isEmpty)
        #expect(repository.disconnectCount == 0)
    }

    @Test func disconnectClearsAndRevokes() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        calendar.disconnect()

        #expect(calendar.account == nil)
        #expect(calendar.calendars.isEmpty)
        #expect(calendar.selectedIds.isEmpty)
        await eventually { repository.disconnectCount == 1 }
    }

    @Test func reconnectWaitsForRevoke() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        calendar.disconnect()
        _ = await calendar.connect()

        #expect(calendar.account == "kate@gmail.com")
        #expect(repository.session == "kate@gmail.com")
        #expect(repository.disconnectCount == 1)
    }

    private func makeRepository() -> FakeGoogleCalendarRepository {
        let repository = FakeGoogleCalendarRepository(calendars: [
            ExternalCalendar(id: "kate", name: "kate@gmail.com", account: "kate@gmail.com", colorHex: "#039BE5", isOwned: true, source: .google),
            ExternalCalendar(id: "family", name: "Family", account: "kate@gmail.com", colorHex: "#0B8043", isOwned: true, source: .google),
            ExternalCalendar(id: "holidays", name: "Holidays", account: "kate@gmail.com", colorHex: "#8E24AA", isOwned: false, source: .google)
        ])
        repository.connectEmail = "kate@gmail.com"
        return repository
    }

    private func makeCalendar(_ repository: FakeGoogleCalendarRepository) -> GoogleCalendar {
        GoogleCalendar(
            repository: repository,
            toastCenter: toastCenter,
            defaults: defaults
        )
    }
}
