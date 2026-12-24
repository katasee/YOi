import Observation

@MainActor
@Observable
final class BookingNotificationFeed {
    private(set) var notifications: [BookingNotification] = []
    var isHeld = false
    private var isListOpen = false
    private var announcedIds: Set<String> = []
    private var bannerIds: Set<String> = []
    private var newRowIds: Set<String> = []
    private var seenIds: Set<String> = []

    var hasUnseen: Bool {
        unseen.isEmpty == false
    }

    var banner: BookingBanner? {
        guard isHeld == false, isListOpen == false else { return nil }

        let waiting = notifications
            .filter { bannerIds.contains($0.id) }
            .sorted { $0.createdAt > $1.createdAt }

        guard let first = waiting.first else { return nil }

        return waiting.count == 1 ? .one(first) : .several(waiting)
    }

    func receive(_ notifications: [BookingNotification]) {
        self.notifications = notifications

        let arrived = Set(unseen.map(\.id)).subtracting(announcedIds)
        announcedIds.formUnion(arrived)

        if isListOpen {
            markUnseenAsNewRows()
        } else {
            bannerIds.formUnion(arrived)
        }
    }

    func dismissBanner() {
        bannerIds = []
    }

    func listOpened() {
        isListOpen = true
        bannerIds = []
        markUnseenAsNewRows()
    }

    func listClosed() {
        isListOpen = false
        newRowIds = []
    }

    func isNew(_ id: String) -> Bool {
        newRowIds.contains(id)
    }

    private var unseen: [BookingNotification] {
        notifications.filter { $0.isSeen == false && seenIds.contains($0.id) == false }
    }

    private func markUnseenAsNewRows() {
        let ids = unseen.map(\.id)
        newRowIds.formUnion(ids)
        seenIds.formUnion(ids)
    }
}
