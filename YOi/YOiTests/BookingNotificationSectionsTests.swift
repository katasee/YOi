import Foundation
import Testing
@testable import YOi

struct BookingNotificationSectionsTests {
    private let now = TestDate.make(2026, 12, 24, 12, 0)

    @Test func splitsAtMidnight() {
        let sections = BookingNotificationSections(
            [
                notification("midnight", createdAt: TestDate.make(2026, 12, 24, 0, 0)),
                notification("before", createdAt: TestDate.make(2026, 12, 23, 23, 59))
            ],
            now: now
        )

        #expect(sections.today.map(\.id) == ["midnight"])
        #expect(sections.earlier.map(\.id) == ["before"])
    }

    @Test func newestFirst() {
        let sections = BookingNotificationSections(
            [
                notification("today-9", createdAt: TestDate.make(2026, 12, 24, 9, 0)),
                notification("old-20", createdAt: TestDate.make(2026, 12, 20, 9, 0)),
                notification("today-11", createdAt: TestDate.make(2026, 12, 24, 11, 0)),
                notification("old-22", createdAt: TestDate.make(2026, 12, 22, 9, 0))
            ],
            now: now
        )

        #expect(sections.today.map(\.id) == ["today-11", "today-9"])
        #expect(sections.earlier.map(\.id) == ["old-22", "old-20"])
    }

    private func notification(_ id: String, createdAt: Date) -> BookingNotification {
        BookingNotification(
            id: id,
            clientId: "olena",
            clientName: "Олена",
            serviceName: "Стрижка",
            date: "2026-12-25",
            time: "14:00",
            createdAt: createdAt,
            isSeen: false
        )
    }
}
