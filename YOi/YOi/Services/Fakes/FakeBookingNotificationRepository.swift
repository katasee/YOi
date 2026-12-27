import Foundation

#if DEBUG
final class FakeBookingNotificationRepository: BookingNotificationRepository {
    private let collection: FakeCollection<BookingNotification>

    init(notifications: [BookingNotification] = []) {
        collection = FakeCollection(notifications)
    }

    var seenIds: Set<String> {
        Set(collection.elements.filter(\.isSeen).map(\.id))
    }

    func observeNotifications() -> AsyncThrowingStream<[BookingNotification], Error> {
        collection.observe { $0 }
    }

    func markSeen(ids: [String]) throws {
        try collection.write { notifications in
            for index in notifications.indices where ids.contains(notifications[index].id) {
                notifications[index].isSeen = true
            }
        }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
