import FirebaseFirestore

final class FirestoreSlotRepository: SlotRepository {
    private let refusals = RefusalFeed()

    private var db: Firestore { Firestore.firestore() }

    func observeSlots() -> AsyncThrowingStream<[Slot], Error> {
        .listening {
            try db.userCollection("slots")
                .whereField("date", isGreaterThanOrEqualTo: Slot.historyStart(now: .now))
                .addSnapshotListener(includeMetadataChanges: true, listener: $0)
        } read: { snapshot in
            snapshot.documents.compactMap { document in
                try? document.data(as: Slot.self)
                    .trustingOnlineFlag(hasPendingWrites: document.metadata.hasPendingWrites)
            }
        }
    }

    func refusedChanges() -> AsyncStream<RefusedChange> {
        refusals.stream()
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

    func book(_ window: ShownWindow, _ booking: SlotBooking) throws {
        try merge(
            SlotFields.booked(booking, sawOnlineBooking: window.isBookedOnline),
            into: window.id,
            completion: reporting(RefusedChange(date: window.date, time: window.time, kind: .book))
        )
    }

    func addBooked(
        _ slots: [Slot],
        _ booking: SlotBooking,
        replacingOnline onlineIds: Set<String>
    ) throws {
        for slot in slots {
            let id = Slot.documentId(date: slot.date, time: slot.time)
            let fields = SlotFields.booked(booking, sawOnlineBooking: onlineIds.contains(id))

            try merge(
                fields.merging(["date": slot.date, "time": slot.time]) { $1 },
                into: id,
                completion: reporting(RefusedChange(date: slot.date, time: slot.time, kind: .book))
            )
        }
    }

    func clearBooking(_ window: ShownWindow) throws {
        try merge(SlotFields.cleared(sawOnlineBooking: window.isBookedOnline), into: window.id)
    }

    func reschedule(
        _ window: ShownWindow,
        _ booking: SlotBooking,
        toDate date: String,
        time: String
    ) throws {
        let collection = try db.userCollection("slots")
        let target = collection.document(Slot.documentId(date: date, time: time))
        let batch = db.batch()

        batch.setData(
            SlotFields.booked(booking, sawOnlineBooking: false)
                .merging(["date": date, "time": time]) { $1 },
            forDocument: target,
            merge: true
        )
        batch.setData(
            SlotFields.cleared(sawOnlineBooking: window.isBookedOnline),
            forDocument: collection.document(window.id),
            merge: true
        )
        batch.commit(completion: reporting(RefusedChange(date: date, time: time, kind: .move(from: window))))
    }

    func delete(_ window: ShownWindow) throws {
        if window.isBookedOnline {
            try clearBooking(window)
        }

        try db.userCollection("slots").document(window.id).delete(
            completion: reporting(RefusedChange(date: window.date, time: window.time, kind: .delete))
        )
    }

    private func reporting(_ change: RefusedChange) -> (Error?) -> Void {
        { [self] error in
            guard Self.isRefusal(error) else { return }

            Task {
                await report(change)
            }
        }
    }

    private func report(_ change: RefusedChange) async {
        let id = Slot.documentId(date: change.date, time: change.time)

        guard
            let document = try? await db.userCollection("slots").document(id).getDocument(source: .server),
            let slot = try? document.data(as: Slot.self),
            ShownWindow(slot).isBookedOnline
        else { return }

        refusals.send(change)
    }

    private static func isRefusal(_ error: Error?) -> Bool {
        guard let error = error as NSError? else { return false }

        return error.domain == FirestoreErrorDomain && error.code == FirestoreErrorCode.permissionDenied.rawValue
    }

    private func merge(
        _ fields: [String: Any],
        into slotId: String,
        completion: ((Error?) -> Void)? = nil
    ) throws {
        try db.userCollection("slots").document(slotId).setData(
            fields,
            merge: true,
            completion: completion
        )
    }
}
