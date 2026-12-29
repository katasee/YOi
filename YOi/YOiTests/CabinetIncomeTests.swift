import Foundation
import Testing
@testable import YOi

struct CabinetIncomeTests {
    @Test func expectedIsWhatIsLeftToEarn() {
        let income = income(revenue: 300, expected: 400)

        #expect(income.amountLabel == price(300))
        #expect(income.expectedLabel == price(100))
        #expect(income.share == 0.75)
        #expect(income.isEmpty == false)
    }

    @Test func nothingBookedIsEmpty() {
        let income = income(revenue: 0, expected: 0)

        #expect(income.amountLabel == price(0))
        #expect(income.expectedLabel == nil)
        #expect(income.share == 0)
        #expect(income.isEmpty)
    }

    @Test func nothingEarnedYetIsNotEmpty() {
        let income = income(revenue: 0, expected: 400)

        #expect(income.expectedLabel == price(400))
        #expect(income.share == 0)
        #expect(income.isEmpty == false)
    }

    @Test func allEarnedExpectsNothing() {
        let income = income(revenue: 400, expected: 400)

        #expect(income.expectedLabel == nil)
        #expect(income.share == 1)
    }

    @Test func trendComparesWithThePreviousMonth() {
        let income = income(revenue: 300, expected: 300, previousRevenue: 200)

        #expect(income.trend?.direction == .up)
        #expect(income.trend?.valueLabel == 0.5.formatted(.percent))
    }

    private func price(_ value: Int) -> String {
        ServiceFormat.price(value, currency: .pln)
    }

    private func income(
        revenue: Int,
        expected: Int,
        previousRevenue: Int? = nil
    ) -> CabinetIncome {
        CabinetIncome(
            totals: MonthlyTotals(
                revenue: revenue,
                previousRevenue: previousRevenue,
                expected: expected,
                visits: 0,
                clients: 0,
                previousClients: nil,
                freeSlots: 0,
                windows: 0,
                bookedWindows: 0,
                isMonthFinished: false
            ),
            currency: .pln
        )
    }
}
