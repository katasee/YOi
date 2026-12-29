extension CabinetIncome {
    init(totals: MonthlyTotals, currency: Currency) {
        let remaining = totals.expected - totals.revenue

        amountLabel = ServiceFormat.price(totals.revenue, currency: currency)
        trend = totals.previousRevenue.flatMap {
            StatsTrend.percent(current: totals.revenue, previous: $0)
        }
        expectedLabel = remaining > 0 ? ServiceFormat.price(remaining, currency: currency) : nil
        share = totals.expected > 0 ? Double(totals.revenue) / Double(totals.expected) : 0
        isEmpty = totals.expected == 0
    }
}
