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

    @Test func bodyHasSummaryThenOneLinePerEntry() {
        let entries = [
            booking("10:00", guest: "Anna", service: "Manicure"),
            booking("13:00", guest: "Olha", service: "Pedicure"),
            plan("18:00"),
        ]

        let lines = DigestNotification(day: day(entries), time: quarterToEight).body.split(separator: "\n")

        #expect(lines.count == 4)
        #expect(lines[1].hasPrefix(DateFormat.displayTime("10:00")))
        #expect(lines[1].hasSuffix("Anna · Manicure"))
        #expect(lines[3].hasSuffix("🏋️ Gym"))
    }

    @Test func noteWithoutServiceHasNoSeparator() {
        let body = DigestNotification(day: day([booking("15:30", guest: "мама")]), time: quarterToEight).body

        #expect(body.split(separator: "\n").last == "\(DateFormat.displayTime("15:30")) мама")
    }

    @Test func summaryLeavesOutZeroPartsAndNamesFirstTime() {
        let notification = DigestNotification(
            day: day([booking("10:00"), booking("11:00")]),
            time: quarterToEight
        )

        let clients = String(localized: "digest.summary.clients \(2)")
        let start = String(localized: "digest.summary.start \(DateFormat.displayTime("10:00"))")
        #expect(notification.body.split(separator: "\n").first == "\(clients) \(start)")
    }

    @Test func summaryJoinsClientsAndPlans() {
        let notification = DigestNotification(day: day([plan("09:00"), booking("10:00")]), time: quarterToEight)

        let clients = String(localized: "digest.summary.clients \(1)")
        let plans = String(localized: "digest.summary.plans \(1)")
        let start = String(localized: "digest.summary.start \(DateFormat.displayTime("09:00"))")
        #expect(notification.body.split(separator: "\n").first == "\(clients) \(plans) \(start)")
    }

    @Test func titleIsTheDaysGreeting() {
        let notification = DigestNotification(day: day([booking("10:00")]), time: quarterToEight)

        #expect(notification.title == DigestGreeting(date: "2026-12-20").title)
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
