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
        repository.readError = .unavailable
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected == false)
        #expect(calendar.account == nil)
        #expect(repository.disconnectCount == 1)
        #expect(toastCenter.message?.text == String(localized: "calendars.failure.connect"))
    }

    @Test func launchShowsStoredAccount() {
        let calendar = makeCalendar(makeRepository(session: "kate@gmail.com"))

        #expect(calendar.account == "kate@gmail.com")
        #expect(calendar.statusText == "kate@gmail.com")
        #expect(calendar.needsConnect == false)
        #expect(calendar.calendars.isEmpty)
    }

    @Test func refreshLoadsCalendarsAndSelectedEvents() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        await calendar.refresh()

        #expect(calendar.calendars.count == 3)
        #expect(calendar.events == [kateEvent])
        #expect(calendar.unavailableSources.isEmpty)
    }

    @Test func relaunchKeepsSelection() async {
        let repository = makeRepository()
        let first = makeCalendar(repository)
        _ = await first.connect()
        first.toggle("family")

        let relaunched = makeCalendar(repository)
        await relaunched.refresh()

        #expect(relaunched.account == "kate@gmail.com")
        #expect(relaunched.selectedIds == ["kate"])
        #expect(relaunched.calendars.count == 3)
    }

    @Test func failedReadShowsLineAndKeepsEvents() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        await calendar.refresh()

        repository.readError = .unavailable
        await calendar.refresh()

        #expect(calendar.unavailableSources == [.google])
        #expect(calendar.events == [kateEvent])
        #expect(calendar.statusText == "kate@gmail.com")
        #expect(calendar.needsConnect == false)

        repository.readError = nil
        await calendar.refresh()

        #expect(calendar.unavailableSources.isEmpty)
    }

    @Test func expiredGrantAsksToReconnect() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        repository.readError = .expired
        await calendar.refresh()

        #expect(calendar.needsConnect)
        #expect(calendar.statusText == String(localized: "calendars.status.reconnect"))
        #expect(calendar.unavailableSources == [.google])
    }

    @Test func reconnectSameAccountKeepsSelection() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        calendar.toggle("family")
        repository.readError = .expired
        await calendar.refresh()

        repository.readError = nil
        _ = await calendar.connect()

        #expect(calendar.selectedIds == ["kate"])
        #expect(calendar.needsConnect == false)
    }

    @Test func connectAnotherAccountResetsSelection() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        calendar.toggle("family")

        repository.connectEmail = "anna@gmail.com"
        _ = await calendar.connect()

        #expect(calendar.account == "anna@gmail.com")
        #expect(calendar.selectedIds == ["kate", "family"])
    }

    @Test func uncheckedCalendarLeavesAtOnceOffline() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        calendar.toggle("holidays")
        await eventually { calendar.events.count == 2 }
        repository.readError = .unavailable

        calendar.toggle("holidays")

        #expect(calendar.events == [kateEvent])
    }

    @Test func toggleReloadsEvents() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        calendar.toggle("holidays")

        await eventually { calendar.events.count == 2 }
    }

    @Test func disconnectDuringRefreshKeepsNothing() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        await calendar.refresh()
        repository.eventsDelay = .milliseconds(200)
        let reads = repository.eventsCount

        let refresh = Task { await calendar.refresh() }
        await eventually { repository.eventsCount == reads + 1 }
        calendar.disconnect()
        await refresh.value

        #expect(calendar.events.isEmpty)
        #expect(calendar.account == nil)
        #expect(calendar.unavailableSources.isEmpty)
    }

    @Test func refreshWhileDisconnectedReadsNothing() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)

        await calendar.refresh()

        #expect(repository.eventsCount == 0)
        #expect(calendar.events.isEmpty)
    }

    @Test func disconnectClearsAndRevokes() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()

        await calendar.refresh()

        calendar.disconnect()

        #expect(calendar.account == nil)
        #expect(calendar.calendars.isEmpty)
        #expect(calendar.selectedIds.isEmpty)
        #expect(calendar.events.isEmpty)
        #expect(calendar.unavailableSources.isEmpty)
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

    private var kateEvent: ExternalEvent {
        event("kate|e1|2026-12-16", calendar: "kate@gmail.com")
    }

    private func event(_ id: String, calendar: String) -> ExternalEvent {
        ExternalEvent(
            id: id,
            title: "Dentist",
            date: "2026-12-16",
            timing: .timed(start: "10:00", end: "11:00"),
            calendarName: calendar,
            colorHex: "#039BE5",
            source: .google
        )
    }

    private func makeRepository(session: String? = nil) -> FakeGoogleCalendarRepository {
        let repository = FakeGoogleCalendarRepository(session: session, calendars: [
            ExternalCalendar(id: "kate", name: "kate@gmail.com", account: "kate@gmail.com", colorHex: "#039BE5", isOwned: true, source: .google),
            ExternalCalendar(id: "family", name: "Family", account: "kate@gmail.com", colorHex: "#0B8043", isOwned: true, source: .google),
            ExternalCalendar(id: "holidays", name: "Holidays", account: "kate@gmail.com", colorHex: "#8E24AA", isOwned: false, source: .google)
        ])
        repository.eventsByCalendar = [
            "kate": [kateEvent],
            "holidays": [event("holidays|e2|2026-12-16", calendar: "Holidays")]
        ]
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
