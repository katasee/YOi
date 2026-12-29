import Foundation

#if DEBUG
enum CabinetPreviewData {
    static let working = CabinetState(
        monthName: "грудень",
        income: CabinetIncome(
            amountLabel: "3 240 zł",
            trend: StatsTrend(direction: .up, valueLabel: "12 %"),
            expectedLabel: "2 120 zł",
            share: 0.6,
            isEmpty: false
        ),
        booking: .on(
            link: AppLinks.bookingPage(slug: "olena"),
            statusText: "3 нові записи за тиждень"
        ),
        statuses: [
            .services: CabinetTileStatus(text: "12 послуг", tone: .neutral),
            .plans: CabinetTileStatus(text: "5 справ", tone: .neutral),
            .calendars: CabinetTileStatus(text: "Google, iPhone", tone: .active),
            .digest: CabinetTileStatus(text: "Щоранку о 8:00", tone: .neutral)
        ]
    )
}
#endif
