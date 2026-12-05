import Foundation
import Testing
@testable import YOi

struct SlotHistoryTests {
    @Test func historyStartIsThreeMonthsBack() {
        #expect(Slot.historyStart(now: TestDate.make(2026, 12, 4, 10)) == "2026-09-04")
    }

    @Test func historyStartClampsToTheMonthEnd() {
        #expect(Slot.historyStart(now: TestDate.make(2026, 5, 31, 12)) == "2026-02-28")
    }

    @Test func liveMonthsSkipAPartlyReadMonth() {
        let start = Slot.liveMonthsStartDate(now: TestDate.make(2026, 12, 4, 10))

        #expect(start == TestDate.make(2026, 10, 1))
    }

    @Test func liveMonthsKeepAWholeMonthAtMidnightOnTheFirst() {
        let start = Slot.liveMonthsStartDate(now: TestDate.make(2026, 12, 1))

        #expect(start == TestDate.make(2026, 9, 1))
    }
}
