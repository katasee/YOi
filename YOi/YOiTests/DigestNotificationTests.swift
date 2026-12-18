import Foundation
import Testing
@testable import YOi

struct DigestNotificationTests {
    private let quarterToEight = ClockTime(minutesOfDay: 465)

    @Test func idAndTriggerComeFromDayAndTime() {
        let notification = DigestNotification(day: day([booking("10:00")]), time: quarterToEight)

        #expect(notification.id == "digest-2026-12-20")
        #expect(notification.fireDate.year == 2026)
        #expect(notification.fireDate.month == 12)
        #expect(notification.fireDate.day == 20)
        #expect(notification.fireDate.hour == 7)
        #expect(notification.fireDate.minute == 45)
        #expect(notification.fireDate.timeZone == nil)
    }

    @Test func bodyHasOneLinePerEntry() {
        let entries = [
            booking("10:00", guest: "Anna", service: "Manicure"),
            booking("13:00", guest: "Olha", service: "Pedicure"),
            plan("18:00"),
        ]

        let lines = DigestNotification(day: day(entries), time: quarterToEight).body.split(separator: "\n")

        #expect(lines.count == 3)
        #expect(lines[0].hasPrefix(DateFormat.displayTime("10:00")))
        #expect(lines[0].hasSuffix("Anna · Manicure"))
        #expect(lines[2].hasSuffix("🏋️ Gym"))
    }

    @Test func noteWithoutServiceHasNoSeparator() {
        let body = DigestNotification(day: day([booking("15:30", guest: "мама")]), time: quarterToEight).body

        #expect(body == "\(DateFormat.displayTime("15:30")) мама")
    }

    @Test func titleLeavesOutZeroParts() {
        let notification = DigestNotification(
            day: day([booking("10:00"), booking("11:00")]),
            time: quarterToEight
        )

        let bookings = String(localized: "digest.title.bookings \(2)")
        #expect(notification.title == String(localized: "digest.title.today \(bookings)"))
    }

    @Test func titleJoinsBookingsAndPlans() {
        let notification = DigestNotification(day: day([booking("10:00"), plan("18:00")]), time: quarterToEight)

        let parts = "\(String(localized: "digest.title.bookings \(1)")), \(String(localized: "digest.title.plans \(1)"))"
        #expect(notification.title == String(localized: "digest.title.today \(parts)"))
    }

    private func day(_ entries: [DigestEntry]) -> DigestDay {
        DigestDay(date: "2026-12-20", entries: entries)
    }

    private func booking(
        _ time: String,
        guest: String = "Anna",
        service: String? = nil
    ) -> DigestEntry {
        DigestEntry(time: time, kind: .booking(guest: guest, service: service))
    }

    private func plan(_ time: String) -> DigestEntry {
        DigestEntry(time: time, kind: .plan(emoji: "🏋️", name: "Gym"))
    }
}
