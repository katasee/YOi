import FirebaseFirestore

private struct StoredNotification: Decodable {
    let date: String
    let time: String
    let clientId: String
    let clientName: String
    let serviceName: String
    let createdAt: Date
    let isSeen: Bool?

    func notification(id: String) -> BookingNotification {
        BookingNotification(
            id: id,
            clientId: clientId,
            clientName: clientName,
            serviceName: serviceName,
            date: date,
            time: time,
            createdAt: createdAt,
            isSeen: isSeen ?? false
        )
    }
}

final class FirestoreBookingNotificationRepository: BookingNotificationRepository {
    private var db: Firestore { Firestore.firestore() }

    func observeNotifications() -> AsyncThrowingStream<[BookingNotification], Error> {
        .listening {
            try db.userCollection("bookingNotifications")
                .whereField("createdAt", isGreaterThanOrEqualTo: BookingNotification.historyStart(now: .now))
                .addSnapshotListener($0)
        } read: { snapshot in
            snapshot.documents.compactMap { document in
                try? document.data(as: StoredNotification.self).notification(id: document.documentID)
            }
        }
    }

    func markSeen(ids: [String]) throws {
        let notifications = try db.userCollection("bookingNotifications")

        for id in ids {
            notifications.document(id).updateData(["isSeen": true], completion: nil)
        }
    }
}
