import Foundation
import Testing
@testable import YOi

struct BookingNotificationAgeTests {
    private let noon = TestDate.make(2026, 12, 24, 12, 0)

    @Test func aFutureDateIsJustNow() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 24, 12, 5), now: noon)

        #expect(text == String(localized: "notifications.age.now"))
    }

    @Test func minutes() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 24, 11, 55), now: noon)

        #expect(text == String(localized: "notifications.age.minutes \(5)"))
    }

    @Test func hours() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 24, 10, 0), now: noon)

        #expect(text == String(localized: "notifications.age.hours \(2)"))
    }

    @Test func minutesWinOverMidnight() {
        let text = BookingNotificationAge.text(
            from: TestDate.make(2026, 12, 23, 23, 50),
            now: TestDate.make(2026, 12, 24, 0, 10)
        )

        #expect(text == String(localized: "notifications.age.minutes \(20)"))
    }

    @Test func yesterday() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 23, 10, 0), now: noon)

        #expect(text == String(localized: "notifications.age.yesterday"))
    }

    @Test func lastEveningIsYesterdayWithinADay() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 23, 20, 0), now: noon)

        #expect(text == String(localized: "notifications.age.yesterday"))
    }

    @Test func sixtyMinutesAreAnHour() {
        let text = BookingNotificationAge.text(from: TestDate.make(2026, 12, 24, 11, 0), now: noon)

        #expect(text == String(localized: "notifications.age.hours \(1)"))
    }

    @Test func twoDaysAgoIsADate() {
        let created = TestDate.make(2026, 12, 22, 23, 59)

        #expect(BookingNotificationAge.text(from: created, now: noon) == DateFormat.dayMonthShort.string(from: created))
    }

    @Test func older() {
        let created = TestDate.make(2026, 12, 20, 10, 0)

        #expect(BookingNotificationAge.text(from: created, now: noon) == DateFormat.dayMonthShort.string(from: created))
    }
}
