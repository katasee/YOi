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

    static let firstDay = CabinetState(
        monthName: "грудень",
        income: CabinetIncome(
            amountLabel: "0 zł",
            trend: nil,
            expectedLabel: nil,
            share: 0,
            isEmpty: true
        ),
        booking: .off,
        statuses: [
            .services: CabinetTileStatus(text: "Додайте з цінами", tone: .invite),
            .plans: CabinetTileStatus(text: "Обід, навчання", tone: .neutral),
            .calendars: CabinetTileStatus(text: "Підключити", tone: .invite),
            .digest: CabinetTileStatus(text: "Вимкнено", tone: .neutral)
        ]
    )

    static let loading = CabinetState(
        monthName: "грудень",
        income: nil,
        booking: .unknown,
        statuses: [:]
    )
}
#endif
