import Testing
@testable import YOi

@MainActor
struct RefusalAlertsTests {
    private let first = Slot(id: "2026-12-24_1400", date: "2026-12-24", time: "14:00")
    private let second = Slot(id: "2026-12-27_1000", date: "2026-12-27", time: "10:00")
    private let booking = SlotBooking(guest: .client(id: "maryna"), service: nil)

    @Test func gathersRefusalsIntoOneNotice() async throws {
        let (repository, alerts, listening) = await makeAlerts()
        defer { listening.cancel() }

        try repository.delete(ShownWindow(first))
        try repository.book(ShownWindow(second), booking)
        await eventually { alerts.isPresented }

        #expect(alerts.notice == RefusalNotice([refused(first, .delete), refused(second, .book)]))
    }

    @Test func keepsTheLastRefusalOfAWindow() async throws {
        let (repository, alerts, listening) = await makeAlerts()
        defer { listening.cancel() }

        try repository.book(ShownWindow(first), booking)
        try repository.delete(ShownWindow(first))
        await eventually { alerts.isPresented }

        #expect(alerts.notice == RefusalNotice([refused(first, .delete)]))
    }

    @Test func waitsForAnOpenPopup() async throws {
        let (repository, alerts, listening) = await makeAlerts()
        defer { listening.cancel() }

        alerts.popupPresenceChanged(true)
        try repository.delete(ShownWindow(first))
        await settle()
        #expect(alerts.isPresented == false)

        alerts.popupPresenceChanged(false)
        #expect(alerts.isPresented)
    }

    @Test func aRefusalDuringTheAlertComesInTheNextOne() async throws {
        let (repository, alerts, listening) = await makeAlerts()
        defer { listening.cancel() }

        try repository.delete(ShownWindow(first))
        await eventually { alerts.isPresented }
        try repository.delete(ShownWindow(second))
        await settle()
        #expect(alerts.notice == RefusalNotice([refused(first, .delete)]))

        alerts.isPresented = false
        await eventually { alerts.isPresented }
        #expect(alerts.notice == RefusalNotice([refused(second, .delete)]))
    }

    private func makeAlerts() async -> (FakeSlotRepository, RefusalAlerts, Task<Void, Never>) {
        let repository = FakeSlotRepository(slots: [taken(first), taken(second)])
        let alerts = RefusalAlerts(slotRepository: repository, gatheringTime: .milliseconds(10))
        let listening = Task { await alerts.observe() }
        await settle()

        return (repository, alerts, listening)
    }

    private func taken(_ slot: Slot) -> Slot {
        var slot = slot
        slot.clientId = "olia"
        slot.bookedOnline = true

        return slot
    }

    private func refused(_ slot: Slot, _ kind: RefusedChange.Kind) -> RefusedChange {
        RefusedChange(date: slot.date, time: slot.time, kind: kind)
    }
}
