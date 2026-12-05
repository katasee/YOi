import Foundation
import Testing
@testable import YOi

struct StatsCalculatorTests {
    private let now = TestDate.make(2026, 12, 4, 10)
    private let december = TestDate.make(2026, 12, 1)

    @Test func monthStartAndId() {
        #expect(StatsCalculator.monthStart(containing: now) == december)
        #expect(StatsCalculator.monthId(december) == "2026-12")
    }

    @Test func staleMonthsAreTheStoredLiveOnes() {
        let stored: Set = ["2026-08", "2026-09", "2026-10", "2026-11"]

        #expect(StatsCalculator.staleMonthIds(storedIds: stored, now: now) == ["2026-10", "2026-11"])
    }

    @Test(arguments: [
        ([], [9]),
        (["2026-06"], [7, 8, 9]),
        (["2026-09"], []),
        (["2026-10"], [9]),
    ] as [(Set<String>, [Int])])
    func missingMonths(stored: Set<String>, months: [Int]) {
        let expected = months.map { TestDate.make(2026, $0, 1) }

        #expect(StatsCalculator.missingMonths(storedIds: stored, now: now) == expected)
    }

    @Test func liveMonthInProgress() {
        let totals = StatsCalculator.totals(
            slots: slots,
            monthStart: december,
            previous: nil,
            now: now
        )

        #expect(totals.revenue == 800)
        #expect(totals.expected == 1500)
        #expect(totals.visits == 3)
        #expect(totals.clients == 2)
        #expect(totals.previousRevenue == 400)
        #expect(totals.previousClients == 1)
        #expect(totals.freeSlots == 1)
        #expect(totals.windows == 6)
        #expect(totals.bookedWindows == 4)
        #expect(totals.isMonthFinished == false)
    }

    @Test func finishedMonthCountsEveryVisitAndFreeWindow() {
        let totals = StatsCalculator.totals(
            slots: slots,
            monthStart: december,
            previous: nil,
            now: TestDate.make(2027, 1, 10)
        )

        #expect(totals.revenue == 1500)
        #expect(totals.visits == 4)
        #expect(totals.freeSlots == 2)
        #expect(totals.isMonthFinished)
    }

    @Test func typedBookingsCountAsVisitsAndOneGuestPerText() {
        let typed = [
            slot("2026-12-02", "10:00", note: "Мама", price: 200),
            slot("2026-12-03", "10:00", note: "мама", price: 100),
            slot("2026-12-03", "12:00", client: "a", price: 300),
            slot("2026-12-15", "10:00", note: "Аня манік", price: 500),
        ]
        let totals = StatsCalculator.totals(
            slots: typed,
            monthStart: december,
            previous: nil,
            now: now
        )

        #expect(totals.revenue == 600)
        #expect(totals.expected == 1100)
        #expect(totals.visits == 3)
        #expect(totals.clients == 2)
        #expect(totals.bookedWindows == 4)
        #expect(totals.freeSlots == 0)
    }

    @Test func liveMonthIgnoresAStaleSummaryOfTheMonthBefore() {
        let totals = StatsCalculator.totals(
            slots: slots,
            monthStart: december,
            previous: september,
            now: now
        )

        #expect(totals.previousRevenue == 400)
        #expect(totals.previousClients == 1)
    }

    @Test func aBookingStartingNowIsAVisit() {
        let totals = StatsCalculator.totals(
            slots: [slot("2026-12-04", "10:00", client: "a", price: 100)],
            monthStart: december,
            previous: nil,
            now: now
        )

        #expect(totals.visits == 1)
        #expect(totals.revenue == 100)
    }

    @Test func archivedPreviousMonthComesFromItsSummary() {
        let totals = StatsCalculator.totals(
            slots: [],
            monthStart: TestDate.make(2026, 10, 1),
            previous: september,
            now: now
        )

        #expect(totals.previousRevenue == 1200)
        #expect(totals.previousClients == 4)
    }

    @Test func archivedPreviousMonthWithoutSummary() {
        let totals = StatsCalculator.totals(
            slots: [],
            monthStart: TestDate.make(2026, 10, 1),
            previous: nil,
            now: now
        )

        #expect(totals.previousRevenue == nil)
        #expect(totals.previousClients == nil)
    }

    @Test func totalsOfAnArchivedMonth() {
        let totals = StatsCalculator.totals(summary: september, previous: nil)

        #expect(totals.expected == 1200)
        #expect(totals.freeSlots == 4)
        #expect(totals.isMonthFinished)
        #expect(totals.previousRevenue == nil)
    }

    @Test func summaryOfAMonth() {
        let summary = StatsCalculator.summary(
            slots: slots,
            monthStart: december,
            now: now
        )

        #expect(summary.id == "2026-12")
        #expect(summary.revenue == 800)
        #expect(summary.windows == 6)
    }

    private var september: MonthlySummary {
        MonthlySummary(
            id: "2026-09",
            revenue: 1200,
            visits: 5,
            clients: 4,
            windows: 9,
            bookedWindows: 5
        )
    }

    private var slots: [Slot] {
        [
            slot("2026-12-02", "10:00", client: "a", price: 500),
            slot("2026-12-03", "12:00", client: "a", price: 300),
            slot("2026-12-04", "09:00", client: "b"),
            slot("2026-12-10", "10:00", client: "c", price: 700),
            slot("2026-12-01", "08:00"),
            slot("2026-12-20", "10:00"),
            slot("2026-11-15", "10:00", client: "d", price: 400),
            slot("2027-01-05", "10:00", client: "e", price: 900),
            slot("garbage", "10:00", client: "f", price: 999),
        ]
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String? = nil,
        note: String? = nil,
        price: Int? = nil
    ) -> Slot {
        Slot(
            date: date,
            time: time,
            clientId: client,
            note: note,
            servicePrice: price
        )
    }
}
