import Testing
@testable import YOi

struct RefusedChangesTests {
    private let free = Slot(id: "2026-12-24_1400", date: "2026-12-24", time: "14:00")
    private let mine = Slot(
        id: "2026-12-24_1000",
        date: "2026-12-24",
        time: "10:00",
        clientId: "maryna"
    )
    private let booking = SlotBooking(guest: .client(id: "maryna"), service: nil)

    private var takenOnline: Slot {
        var slot = free
        slot.clientId = "olia"
        slot.bookedOnline = true

        return slot
    }

    @Test func reportsADeleteOfAWindowTakenMeanwhile() async throws {
        let repository = FakeSlotRepository(slots: [takenOnline])
        let changes = repository.refusedChanges()

        try repository.delete(ShownWindow(free))

        #expect(await first(of: changes) == refused(.delete))
    }

    @Test func reportsABookingOfAWindowTakenMeanwhile() async throws {
        let repository = FakeSlotRepository(slots: [takenOnline])
        let changes = repository.refusedChanges()

        try repository.book(ShownWindow(free), booking)

        #expect(await first(of: changes) == refused(.book))
    }

    @Test func reportsOnlyTheTakenWindowOfARegularBooking() async throws {
        let repository = FakeSlotRepository(slots: [takenOnline])
        let changes = repository.refusedChanges()

        try repository.addBooked(
            [Slot(date: "2026-12-17", time: "14:00"), free],
            booking,
            replacingOnline: []
        )

        #expect(await first(of: changes) == refused(.book))
    }

    @Test func reportsAMoveOntoAWindowTakenMeanwhile() async throws {
        let repository = FakeSlotRepository(slots: [mine, takenOnline])
        let changes = repository.refusedChanges()

        try repository.reschedule(
            ShownWindow(mine),
            booking,
            toDate: free.date,
            time: free.time
        )

        #expect(await first(of: changes) == refused(.move(from: ShownWindow(mine))))
    }

    @Test func staysSilentWhenSheSawTheOnlineBooking() async throws {
        let repository = FakeSlotRepository(slots: [takenOnline, mine])
        let changes = repository.refusedChanges()

        try repository.delete(ShownWindow(takenOnline))
        try repository.addBooked([takenOnline], booking, replacingOnline: [])

        #expect(await first(of: changes, orAfter: .milliseconds(50)) == nil)
    }

    @Test func aNewListenerKeepsReceiving() async throws {
        let repository = FakeSlotRepository(slots: [takenOnline])
        _ = repository.refusedChanges()
        let changes = repository.refusedChanges()

        try repository.delete(ShownWindow(free))

        #expect(await first(of: changes) == refused(.delete))
    }

    private func refused(_ kind: RefusedChange.Kind) -> RefusedChange {
        RefusedChange(date: free.date, time: free.time, kind: kind)
    }

    private func first(
        of changes: AsyncStream<RefusedChange>,
        orAfter limit: Duration = .seconds(2)
    ) async -> RefusedChange? {
        await withTaskGroup(of: RefusedChange?.self) { group in
            group.addTask { await changes.first { _ in true } }
            group.addTask {
                try? await Task.sleep(for: limit)
                return nil
            }
            let change = await group.next() ?? nil
            group.cancelAll()

            return change
        }
    }
}
