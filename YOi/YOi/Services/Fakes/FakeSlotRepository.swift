import Foundation

#if DEBUG
final class FakeSlotRepository: SlotRepository {
    private let collection: FakeCollection<Slot>
    private let refusals = RefusalFeed()

    init(slots: [Slot] = []) {
        collection = FakeCollection(slots)
    }

    var slots: [Slot] {
        collection.elements
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    var holdsSnapshots: Bool {
        get { collection.holdsSnapshots }
        set { collection.holdsSnapshots = newValue }
    }

    func observeSlots() -> AsyncThrowingStream<[Slot], Error> {
        collection.observe { $0 }
    }

    func refusedChanges() -> AsyncStream<RefusedChange> {
        refusals.stream()
    }

    func fetchSlots(from: String, to: String) async throws -> [Slot] {
        collection.elements.filter { $0.date >= from && $0.date < to }
    }

    func add(_ slots: [Slot]) throws {
        try collection.write { stored in
            for slot in slots {
                let id = Slot.documentId(date: slot.date, time: slot.time)

                guard stored.contains(where: { $0.id == id }) == false else { continue }

                stored.append(Slot(id: id, date: slot.date, time: slot.time))
            }
        }
    }

    func book(_ window: ShownWindow, _ booking: SlotBooking) throws {
        let change = RefusedChange(date: window.date, time: window.time, kind: .book)

        try changeSlot(window, refusedAs: change) { Self.apply(booking, to: &$0) }
    }

    func addBooked(
        _ slots: [Slot],
        _ booking: SlotBooking,
        replacingOnline onlineIds: Set<String>
    ) throws {
        try collection.write { stored in
            for slot in slots {
                let id = Slot.documentId(date: slot.date, time: slot.time)

                guard onlineIds.contains(id) || Self.isBookedOnline(id, in: stored) == false else {
                    refusals.send(RefusedChange(date: slot.date, time: slot.time, kind: .book))
                    continue
                }

                Self.book(booking, date: slot.date, time: slot.time, in: &stored)
            }
        }
    }

    func clearBooking(_ window: ShownWindow) throws {
        try changeSlot(window, refusedAs: nil) { Self.apply(nil, to: &$0) }
    }

    func reschedule(
        _ window: ShownWindow,
        _ booking: SlotBooking,
        toDate date: String,
        time: String
    ) throws {
        try collection.write { stored in
            let targetId = Slot.documentId(date: date, time: time)

            guard Self.accepts(window, in: stored), Self.isBookedOnline(targetId, in: stored) == false else {
                refusals.send(RefusedChange(date: date, time: time, kind: .move(from: window)))
                return
            }

            if let index = stored.firstIndex(where: { $0.id == window.id }) {
                Self.apply(nil, to: &stored[index])
            }

            Self.book(booking, date: date, time: time, in: &stored)
        }
    }

    func delete(_ window: ShownWindow) throws {
        try collection.write { stored in
            guard Self.accepts(window, in: stored) else {
                refusals.send(RefusedChange(date: window.date, time: window.time, kind: .delete))
                return
            }

            stored.removeAll { $0.id == window.id }
        }
    }

    func failListeners() {
        collection.failListeners()
    }

    private static func book(
        _ booking: SlotBooking,
        date: String,
        time: String,
        in stored: inout [Slot]
    ) {
        let id = Slot.documentId(date: date, time: time)

        if let index = stored.firstIndex(where: { $0.id == id }) {
            apply(booking, to: &stored[index])
        } else {
            var slot = Slot(id: id, date: date, time: time)
            apply(booking, to: &slot)
            stored.append(slot)
        }
    }

    private static func apply(_ booking: SlotBooking?, to slot: inout Slot) {
        slot.clientId = booking?.guest.clientId
        slot.note = booking?.guest.note
        slot.serviceId = booking?.serviceId
        slot.serviceName = booking?.serviceName
        slot.servicePrice = booking?.servicePrice
        slot.bookedOnline = nil
    }

    private static func accepts(_ window: ShownWindow, in stored: [Slot]) -> Bool {
        window.isBookedOnline || isBookedOnline(window.id, in: stored) == false
    }

    private static func isBookedOnline(_ id: String, in stored: [Slot]) -> Bool {
        stored.contains { $0.id == id && $0.bookedOnline == true }
    }

    private func changeSlot(
        _ window: ShownWindow,
        refusedAs change: RefusedChange?,
        _ apply: (inout Slot) -> Void
    ) throws {
        try collection.write { stored in
            guard Self.accepts(window, in: stored) else {
                change.map(refusals.send)
                return
            }

            guard let index = stored.firstIndex(where: { $0.id == window.id }) else { return }

            apply(&stored[index])
        }
    }
}
#endif
