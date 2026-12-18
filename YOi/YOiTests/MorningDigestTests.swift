import Foundation
import Testing
@testable import YOi

@MainActor
struct MorningDigestTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let scheduler = FakeNotificationScheduler()
    private let slots = FakeSlotRepository(
        slots: [Slot(id: "booked", date: "2026-12-19", time: "10:00", clientId: "anna")]
    )
    private let events = FakeEventRepository()
    private let clients = FakeClientRepository(
        clients: [Client(id: "anna", name: "Anna", createdAt: TestDate.make(2026, 12, 1))]
    )

    @Test func defaultsToOffAtEight() {
        let digest = makeDigest()

        #expect(digest.isEnabled == false)
        #expect(digest.time.minutesOfDay == 480)
    }

    @Test func enableSchedulesBookedDays() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }

        await digest.enable()

        await eventually { scheduler.scheduled.map(\.id) == ["digest-2026-12-19"] }
        #expect(makeDigest().isEnabled)
    }

    @Test func deniedPermissionTurnsOff() async {
        scheduler.grantsAccess = false
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }

        await digest.enable()
        await settle()

        #expect(digest.isEnabled == false)
        #expect(digest.isDenied)
        #expect(scheduler.replaceCount == 0)
    }

    @Test func disableRemovesDigests() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }
        await digest.enable()
        await eventually { scheduler.scheduled.isEmpty == false }

        digest.disable()

        await eventually { scheduler.removeCount == 1 }
        #expect(scheduler.scheduled.isEmpty)
        #expect(makeDigest().isEnabled == false)
    }

    @Test func setTimePersistsAndReschedules() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }
        await digest.enable()

        digest.setTime(ClockTime(minutesOfDay: 435))

        await eventually { scheduler.scheduled.first?.fireDate.hour == 7 }
        #expect(scheduler.scheduled.first?.fireDate.minute == 15)
        #expect(makeDigest().time.minutesOfDay == 435)
    }

    @Test func waitsForAllThreeListeners() async throws {
        clients.holdsSnapshots = true
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }

        await digest.enable()
        await settle()
        #expect(scheduler.replaceCount == 0)

        _ = try await clients.add(Client(id: "olha", name: "Olha", createdAt: TestDate.make(2026, 12, 2)))

        await eventually { scheduler.scheduled.map(\.id) == ["digest-2026-12-19"] }
        #expect(scheduler.scheduled.first?.body.contains("Anna") == true)
    }

    @Test func failedListenerKeepsQueue() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }
        await digest.enable()
        await eventually { scheduler.scheduled.isEmpty == false }
        let replaces = scheduler.replaceCount

        slots.failListeners()
        await settle()
        digest.setTime(ClockTime(minutesOfDay: 435))
        await settle()

        #expect(scheduler.replaceCount == replaces)
        #expect(scheduler.scheduled.first?.fireDate.hour == 8)
    }

    @Test func lastRebuildWins() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }
        await digest.enable()
        await eventually { scheduler.scheduled.isEmpty == false }
        let replaces = scheduler.replaceCount

        digest.setTime(ClockTime(minutesOfDay: 420))
        digest.setTime(ClockTime(minutesOfDay: 570))

        await eventually { scheduler.scheduled.first?.fireDate.hour == 9 }
        await settle()
        #expect(scheduler.replaceCount == replaces + 1)
    }

    @Test func stoppedObservingSchedulesNothing() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        await digest.enable()
        await eventually { scheduler.scheduled.isEmpty == false }
        let replaces = scheduler.replaceCount

        observing.cancel()
        await settle()
        digest.setTime(ClockTime(minutesOfDay: 435))
        await settle()

        #expect(scheduler.replaceCount == replaces)
    }

    @Test func revokedAccessShowsDenied() async {
        let digest = makeDigest()
        let observing = Task { await digest.observe() }
        defer { observing.cancel() }
        await digest.enable()

        scheduler.accessValue = .denied
        await digest.refreshAccess()

        #expect(digest.isDenied)
        #expect(digest.isEnabled == false)
        await eventually { scheduler.removeCount == 1 }
    }

    private func makeDigest() -> MorningDigest {
        MorningDigest(
            scheduler: scheduler,
            slotRepository: slots,
            eventRepository: events,
            clientRepository: clients,
            defaults: defaults,
            now: { TestDate.make(2026, 12, 18, 9) }
        )
    }
}
