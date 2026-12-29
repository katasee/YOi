import Foundation
import Observation

@MainActor
@Observable
final class BookingNotificationFeed {
    private static let recentDays = 7

    private(set) var notifications: [BookingNotification] = []
    private(set) var hasLoaded = false
    private(set) var hasFailed = false
    private(set) var attempt = 0
    var isHeld = false
    private var isListOpen = false
    private var announcedIds: Set<String> = []
    private var bannerIds: Set<String> = []
    private var newRowIds: Set<String> = []
    private var seenIds: Set<String> = []
    private let repository: BookingNotificationRepository

    init(repository: BookingNotificationRepository) {
        self.repository = repository
    }

    var hasUnseen: Bool {
        unseen.isEmpty == false
    }

    var banner: BookingBanner? {
        guard isHeld == false else { return nil }

        let waiting = unseen
            .filter { bannerIds.contains($0.id) }
            .sorted { $0.createdAt > $1.createdAt }

        guard let first = waiting.first else { return nil }

        return waiting.count == 1 ? .one(first) : .several(waiting)
    }

    func recentCount(now: Date) -> Int? {
        guard
            hasLoaded,
            hasFailed == false,
            let start = DateFormat.calendar.date(byAdding: .day, value: -Self.recentDays, to: now)
        else { return nil }

        return notifications.count { $0.createdAt > start }
    }

    func observe() async {
        do {
            for try await notifications in repository.observeNotifications() {
                hasLoaded = true
                hasFailed = false
                receive(notifications)
            }
        } catch {
            hasLoaded = true
            hasFailed = true
            notifications = []
        }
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

    func bannerOpened() {
        if case .one(let notification) = banner {
            markSeen([notification.id])
        }

        dismissBanner()
    }

    func opened(_ id: String) {
        markSeen([id])
    }

    func listOpened() {
        isListOpen = true
        bannerIds = []
        markUnseenAsNewRows()

        if hasFailed {
            attempt += 1
        }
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
        markSeen(ids)
    }

    private func markSeen(_ ids: [String]) {
        guard ids.isEmpty == false else { return }

        seenIds.formUnion(ids)
        try? repository.markSeen(ids: ids)
    }
}
