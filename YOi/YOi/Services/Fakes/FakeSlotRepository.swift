import Foundation

#if DEBUG
final class FakeSlotRepository: SlotRepository {
    private let collection: FakeCollection<Slot>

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

    func book(slotId: String, _ booking: SlotBooking) throws {
        try changeSlot(slotId) { Self.apply(booking, to: &$0) }
    }

    func addBooked(_ slots: [Slot], _ booking: SlotBooking) throws {
        try collection.write { stored in
            for slot in slots {
                Self.book(booking, date: slot.date, time: slot.time, in: &stored)
            }
        }
    }

    func clearBooking(slotId: String) throws {
        try changeSlot(slotId) { Self.apply(nil, to: &$0) }
    }

    func reschedule(
        slotId: String,
        _ booking: SlotBooking,
        toDate date: String,
        time: String
    ) throws {
        try collection.write { stored in
            if let index = stored.firstIndex(where: { $0.id == slotId }) {
                Self.apply(nil, to: &stored[index])
            }

            Self.book(booking, date: date, time: time, in: &stored)
        }
    }

    func delete(id: String) throws {
        try collection.write { $0.removeAll { $0.id == id } }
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
    }

    private func changeSlot(_ id: String, _ apply: (inout Slot) -> Void) throws {
        try collection.write { stored in
            guard let index = stored.firstIndex(where: { $0.id == id }) else { return }

            apply(&stored[index])
        }
    }
}
#endif
