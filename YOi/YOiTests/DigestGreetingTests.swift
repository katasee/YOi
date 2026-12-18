import Foundation
import Testing
@testable import YOi

struct DigestGreetingTests {
    @Test func consecutiveDaysNeverRepeatWithinACycle() {
        let start = TestDate.make(2026, 12, 28)
        let greetings = (0..<DigestGreeting.allCases.count).map { offset in
            let date = DateFormat.calendar.date(byAdding: .day, value: offset, to: start)!
            return DigestGreeting(date: DateFormat.date.string(from: date))
        }

        #expect(Set(greetings).count == DigestGreeting.allCases.count)
    }

    @Test func sameDateKeepsItsGreeting() {
        #expect(DigestGreeting(date: "2026-12-20") == DigestGreeting(date: "2026-12-20"))
    }

    @Test func sameWeekdayChangesGreeting() {
        #expect(DigestGreeting(date: "2026-12-21") != DigestGreeting(date: "2026-12-28"))
    }
}
