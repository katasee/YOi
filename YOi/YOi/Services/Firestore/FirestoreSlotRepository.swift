import FirebaseFirestore

final class FirestoreSlotRepository: SlotRepository {
    private var db: Firestore { Firestore.firestore() }

    func observeSlots() -> AsyncThrowingStream<[Slot], Error> {
        .listening {
            try db.userCollection("slots")
                .whereField("date", isGreaterThanOrEqualTo: Slot.historyStart(now: .now))
                .addSnapshotListener($0)
        } read: { snapshot in
            snapshot.documents.compactMap { try? $0.data(as: Slot.self) }
        }
    }

    func fetchSlots(from: String, to: String) async throws -> [Slot] {
        let snapshot = try await db.userCollection("slots")
            .whereField("date", isGreaterThanOrEqualTo: from)
            .whereField("date", isLessThan: to)
            .getDocuments(source: .server)

        return snapshot.documents.compactMap { try? $0.data(as: Slot.self) }
    }

    func add(_ slots: [Slot]) throws {
        let collection = try db.userCollection("slots")
        let batch = db.batch()

        for slot in slots {
            batch.setData(
                ["date": slot.date, "time": slot.time],
                forDocument: collection.document(Slot.documentId(date: slot.date, time: slot.time)),
                merge: true
            )
        }

        batch.commit(completion: nil)
    }

    func book(slotId: String, _ booking: SlotBooking) throws {
        try merge(SlotFields.booked(booking), into: slotId)
    }

    func rebook(slotId: String, _ booking: SlotBooking) throws {
        try merge(SlotFields.rebooked(booking), into: slotId)
    }

    func addBooked(
        _ slots: [Slot],
        _ booking: SlotBooking,
        replacing bookedIds: Set<String>
    ) throws {
        for slot in slots {
            let id = Slot.documentId(date: slot.date, time: slot.time)
            let fields = bookedIds.contains(id) ? SlotFields.rebooked(booking) : SlotFields.booked(booking)

            try merge(fields.merging(["date": slot.date, "time": slot.time]) { $1 }, into: id)
        }
    }

    func clearBooking(slotId: String) throws {
        try merge(SlotFields.cleared, into: slotId)
    }

    func reschedule(
        slotId: String,
        _ booking: SlotBooking,
        toDate date: String,
        time: String
    ) throws {
        let collection = try db.userCollection("slots")
        let target = collection.document(Slot.documentId(date: date, time: time))
        let batch = db.batch()

        batch.setData(
            SlotFields.booked(booking).merging(["date": date, "time": time]) { $1 },
            forDocument: target,
            merge: true
        )
        batch.setData(
            SlotFields.cleared,
            forDocument: collection.document(slotId),
            merge: true
        )
        batch.commit(completion: nil)
    }

    func delete(_ window: ShownWindow) throws {
        if window.isBooked {
            try clearBooking(slotId: window.id)
        }

        try db.userCollection("slots").document(window.id).delete(completion: nil)
    }

    private func merge(_ fields: [String: Any], into slotId: String) throws {
        try db.userCollection("slots").document(slotId).setData(
            fields,
            merge: true,
            completion: nil
        )
    }
}
