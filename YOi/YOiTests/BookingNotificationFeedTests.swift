import Foundation
import Testing
@testable import YOi

@MainActor
struct BookingNotificationFeedTests {
    private let feed = BookingNotificationFeed(repository: FakeBookingNotificationRepository())
    private let a = notification("a", hour: 9)
    private let b = notification("b", hour: 10)
    private let c = notification("c", hour: 11)

    @Test func oneBooking() {
        feed.receive([a])

        #expect(feed.banner == .one(a))
        #expect(feed.hasUnseen)
    }

    @Test func severalBookingsNewestFirst() {
        feed.receive([a, c, b])

        #expect(feed.banner == .several([c, b, a]))
    }

    @Test func seenOnesMakeNoBanner() {
        feed.receive([Self.notification("a", hour: 9, isSeen: true)])

        #expect(feed.banner == nil)
        #expect(feed.hasUnseen == false)
    }

    @Test func aSecondBookingJoinsTheShownBanner() {
        feed.receive([a])
        feed.receive([b, a])

        #expect(feed.banner == .several([b, a]))
    }

    @Test func aRepeatedSnapshotDoesNotReturnADismissedBanner() {
        feed.receive([a])
        feed.dismissBanner()
        feed.receive([a])

        #expect(feed.banner == nil)
        #expect(feed.hasUnseen)
    }

    @Test func afterADismissalOnlyTheNextBookingShows() {
        feed.receive([b, a])
        feed.dismissBanner()
        feed.receive([c, b, a])

        #expect(feed.banner == .one(c))
    }

    @Test func openingTheListClearsTheDotAndTheBanner() {
        feed.receive([a])
        feed.listOpened()
        feed.listClosed()
        feed.receive([a])

        #expect(feed.banner == nil)
        #expect(feed.hasUnseen == false)
    }

    @Test func newRowsKeepTheirDotUntilTheListCloses() {
        feed.receive([a])
        feed.listOpened()
        let whileOpen = feed.isNew("a")
        feed.listClosed()

        #expect(whileOpen)
        #expect(feed.isNew("a") == false)
    }

    @Test func aBookingDuringAnOpenListIsOnlyANewRow() {
        feed.listOpened()
        feed.receive([a])

        #expect(feed.isNew("a"))
        #expect(feed.hasUnseen == false)

        feed.listClosed()

        #expect(feed.banner == nil)
    }

    @Test func aBookingSeenElsewhereLeavesTheBanner() {
        feed.receive([b, a])
        feed.receive([b, Self.notification("a", hour: 9, isSeen: true)])

        #expect(feed.banner == .one(b))
    }

    @Test func aHeldBannerWaits() {
        feed.isHeld = true
        feed.receive([a])
        let whileHeld = feed.banner
        feed.isHeld = false

        #expect(whileHeld == nil)
        #expect(feed.banner == .one(a))
    }

    @Test func openingTheListStoresEveryUnseenOne() {
        let (repository, feed) = stored([a, b])
        feed.receive([a, b])
        feed.listOpened()

        #expect(repository.seenIds == ["a", "b"])
    }

    @Test func openingAOneBookingBannerStoresOnlyThatOne() {
        let (repository, feed) = stored([a, b])
        feed.receive([a])
        feed.dismissBanner()
        feed.receive([b, a])
        feed.bannerOpened()

        #expect(repository.seenIds == ["b"])
        #expect(feed.banner == nil)
        #expect(feed.hasUnseen)
    }

    @Test func aBookingOpenedFromAPushLeavesTheBanner() {
        let (repository, feed) = stored([a, b])
        feed.receive([b, a])

        feed.opened("a")

        #expect(feed.banner == .one(b))
        #expect(repository.seenIds == ["a"])
    }

    @Test func aPushOpenedBeforeTheFirstSnapshotMakesNoBanner() {
        feed.opened("a")
        feed.receive([a])

        #expect(feed.banner == nil)
        #expect(feed.hasUnseen == false)
    }

    @Test func aBannerOfSeveralOrASwipedOneStoresNothing() {
        let (repository, feed) = stored([a, b])
        feed.receive([a, b])
        feed.dismissBanner()
        let afterSwipe = repository.seenIds
        feed.receive([c, a, b])
        feed.dismissBanner()

        let (other, several) = stored([a, b])
        several.receive([a, b])
        several.bannerOpened()

        #expect(afterSwipe.isEmpty)
        #expect(other.seenIds.isEmpty)
    }

    @Test func aFailedListenerIsNotAnEmptyListAndCanBeRetried() async {
        let (repository, feed) = stored([a])
        let first = Task { await feed.observe() }
        await eventually { feed.notifications == [a] }

        repository.failListeners()
        await eventually { feed.hasFailed }
        await first.value
        let attempt = feed.attempt
        feed.listOpened()

        #expect(feed.notifications.isEmpty)
        #expect(feed.attempt == attempt + 1)

        let second = Task { await feed.observe() }
        defer { second.cancel() }
        await eventually { feed.hasFailed == false && feed.notifications.map(\.id) == ["a"] }
    }

    @Test func recentCountCoversSevenDays() async {
        let (repository, feed) = stored([
            Self.notification("edge", hour: 12),
            Self.notification("inside", hour: 13),
            Self.notification("seen", hour: 14, isSeen: true),
        ])
        let now = TestDate.make(2026, 12, 31, 12)
        #expect(feed.recentCount(now: now) == nil)

        let observing = Task { await feed.observe() }
        await eventually { feed.recentCount(now: now) == 2 }

        repository.failListeners()
        await observing.value

        #expect(feed.recentCount(now: now) == nil)
    }

    private func stored(
        _ notifications: [BookingNotification]
    ) -> (FakeBookingNotificationRepository, BookingNotificationFeed) {
        let repository = FakeBookingNotificationRepository(notifications: notifications)

        return (repository, BookingNotificationFeed(repository: repository))
    }

    private static func notification(
        _ id: String,
        hour: Int,
        isSeen: Bool = false
    ) -> BookingNotification {
        BookingNotification(
            id: id,
            clientId: "olena",
            clientName: "Олена",
            serviceName: "Стрижка",
            date: "2026-12-25",
            time: "14:00",
            createdAt: TestDate.make(2026, 12, 24, hour),
            isSeen: isSeen
        )
    }
}
