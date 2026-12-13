import Foundation
import Testing
@testable import YOi

@MainActor
struct DeviceCalendarTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!

    @Test func connectSelectsOwnedAndLoadsTheirEvents() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected)
        #expect(calendar.status == .connected)
        #expect(calendar.selectedIds == ["home", "work"])
        await eventually { calendar.events.map(\.id) == ["home-event", "work-event"] }
        #expect(repository.requestCount == 1)
    }

    @Test func connectAfterDisconnectAsksNoAgain() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)

        _ = await calendar.connect()
        calendar.disconnect()
        let connected = await calendar.connect()

        #expect(connected)
        #expect(repository.requestCount == 1)
    }

    @Test func deniedPromptIsNotUnavailable() async {
        let repository = makeRepository()
        repository.grantsAccess = false
        let calendar = makeCalendar(repository)

        let connected = await calendar.connect()

        #expect(connected == false)
        #expect(calendar.status == .denied)
        #expect(calendar.unavailableSources.isEmpty)
        #expect(calendar.events.isEmpty)
    }

    @Test func selectionSurvivesRelaunch() async {
        let repository = makeRepository()
        let first = makeCalendar(repository)
        _ = await first.connect()
        first.toggle("work")

        let relaunched = makeCalendar(repository)
        let task = Task { await relaunched.observeChanges() }
        defer { task.cancel() }

        #expect(relaunched.selectedIds == ["home"])
        await eventually { relaunched.events.map(\.id) == ["home-event"] }
    }

    @Test func lastToggleWins() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        await eventually { calendar.events.isEmpty == false }

        repository.eventsDelay = .milliseconds(100)
        calendar.toggle("work")
        repository.eventsDelay = nil
        calendar.toggle("birthdays")

        await eventually { calendar.events.map(\.id) == ["birthdays-event", "home-event"] }
        try? await Task.sleep(for: .milliseconds(150))
        #expect(calendar.events.map(\.id) == ["birthdays-event", "home-event"])
    }

    @Test func disconnectDuringLoadEndsEmpty() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        await eventually { calendar.events.isEmpty == false }
        repository.eventsDelay = .milliseconds(100)

        calendar.toggle("birthdays")
        calendar.disconnect()
        try? await Task.sleep(for: .milliseconds(150))

        #expect(calendar.events.isEmpty)
        #expect(calendar.status == .disconnected)
    }

    @Test func storeChangeReloads() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        let task = Task { await calendar.observeChanges() }
        defer { task.cancel() }
        await eventually { calendar.events.count == 2 }

        repository.eventsByCalendar["home"]?.append(event("home-later", calendar: "home"))
        repository.sendChange()

        await eventually { calendar.events.map(\.id).contains("home-later") }
    }

    @Test func revokedAccessIsUnavailable() async {
        let repository = makeRepository()
        _ = await makeCalendar(repository).connect()
        repository.access = .denied

        let relaunched = makeCalendar(repository)
        let task = Task { await relaunched.observeChanges() }
        defer { task.cancel() }
        await settle()

        #expect(relaunched.status == .denied)
        #expect(relaunched.events.isEmpty)
        #expect(relaunched.unavailableSources == [.iPhone])
    }

    @Test func newCalendarStartsUnselected() async {
        let repository = makeRepository()
        let calendar = makeCalendar(repository)
        _ = await calendar.connect()
        let task = Task { await calendar.observeChanges() }
        defer { task.cancel() }

        repository.calendarList.append(externalCalendar("gym", isOwned: true))
        repository.eventsByCalendar["gym"] = [event("gym-event", calendar: "gym")]
        repository.sendChange()

        await eventually { calendar.calendars.map(\.id).contains("gym") }
        await settle()
        #expect(calendar.isSelected("gym") == false)
        #expect(calendar.events.map(\.id).contains("gym-event") == false)
    }

    @Test(arguments: [
        (CalendarAccess.notDetermined, "calendars.status.disconnected"),
        (.granted, "calendars.status.connected"),
        (.denied, "calendars.status.denied")
    ])
    func statusTextFollowsStatus(access: CalendarAccess, key: String) async {
        let repository = makeRepository()
        _ = await makeCalendar(repository).connect()
        repository.access = access

        let relaunched = makeCalendar(repository)

        #expect(relaunched.statusText == String(localized: String.LocalizationValue(key)))
    }

    private func makeCalendar(_ repository: FakeDeviceCalendarRepository) -> DeviceCalendar {
        DeviceCalendar(
            repository: repository,
            defaults: defaults,
            now: { TestDate.make(2026, 12, 16, 12) }
        )
    }

    private func makeRepository() -> FakeDeviceCalendarRepository {
        FakeDeviceCalendarRepository(
            calendars: [
                externalCalendar("home", isOwned: true),
                externalCalendar("work", isOwned: true),
                externalCalendar("birthdays", isOwned: false)
            ],
            eventsByCalendar: [
                "home": [event("home-event", calendar: "home")],
                "work": [event("work-event", calendar: "work")],
                "birthdays": [event("birthdays-event", calendar: "birthdays")]
            ]
        )
    }

    private func externalCalendar(_ id: String, isOwned: Bool) -> ExternalCalendar {
        ExternalCalendar(
            id: id,
            name: id,
            account: "iCloud",
            colorHex: "#FF9500",
            isOwned: isOwned,
            source: .iPhone
        )
    }

    private func event(_ id: String, calendar: String) -> ExternalEvent {
        ExternalEvent(
            id: id,
            title: id,
            date: "2026-12-16",
            timing: .allDay,
            calendarName: calendar,
            colorHex: "#FF9500",
            source: .iPhone
        )
    }
}
