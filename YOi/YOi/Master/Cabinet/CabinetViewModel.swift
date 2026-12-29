import Foundation
import Observation

@MainActor
@Observable
final class CabinetViewModel {
    private(set) var bookingLink: URL?

    private var serviceCount: Int?
    private var templateCount: Int?
    private var hasLoadedPage = false

    private let serviceRepository: ServiceRepository
    private let templateRepository: EventTemplateRepository
    private let pageRepository: BookingPageRepository
    private let stats: StatsViewModel
    private let feed: BookingNotificationFeed
    private let digest: MorningDigest
    private let calendars: [any CalendarSourceControl]
    private let now: () -> Date

    init(
        serviceRepository: ServiceRepository,
        templateRepository: EventTemplateRepository,
        pageRepository: BookingPageRepository,
        stats: StatsViewModel,
        feed: BookingNotificationFeed,
        digest: MorningDigest,
        calendars: [any CalendarSourceControl],
        now: @escaping () -> Date = { .now }
    ) {
        self.serviceRepository = serviceRepository
        self.templateRepository = templateRepository
        self.pageRepository = pageRepository
        self.stats = stats
        self.feed = feed
        self.digest = digest
        self.calendars = calendars
        self.now = now
    }

    func state(currency: Currency) -> CabinetState {
        var statuses: [CabinetTile: CabinetTileStatus] = [
            .calendars: calendarsStatus,
            .digest: digestStatus
        ]
        statuses[.services] = serviceCount.map(servicesStatus)
        statuses[.plans] = templateCount.map(plansStatus)

        return CabinetState(
            monthName: stats.currentMonthName,
            income: stats.currentTotals.map { CabinetIncome(totals: $0, currency: currency) },
            booking: booking,
            statuses: statuses
        )
    }

    func observeServices() async {
        do {
            for try await services in serviceRepository.observeServices() {
                serviceCount = services.count
            }
        } catch {
            serviceCount = nil
        }
    }

    func observeTemplates() async {
        do {
            for try await templates in templateRepository.observeTemplates() {
                templateCount = templates.count
            }
        } catch {
            templateCount = nil
        }
    }

    func observePage() async {
        do {
            for try await page in pageRepository.observePage() {
                bookingLink = page?.publicLink
                hasLoadedPage = true
            }
        } catch {
            bookingLink = nil
            hasLoadedPage = false
        }
    }

    private var booking: CabinetBooking {
        guard hasLoadedPage else { return .unknown }
        guard let bookingLink else { return .off }

        return .on(link: bookingLink, statusText: feed.recentCount(now: now()).map(bookingText))
    }

    private var calendarsStatus: CabinetTileStatus {
        let working = calendars.filter { $0.isConnected && $0.hasLostAccess == false }

        if working.isEmpty == false {
            return CabinetTileStatus(
                text: working.map(\.source.brand).joined(separator: ", "),
                tone: .active
            )
        }

        if calendars.contains(where: \.hasLostAccess) {
            return CabinetTileStatus(text: String(localized: "calendars.status.denied"), tone: .neutral)
        }

        return CabinetTileStatus(text: String(localized: "cabinet.calendars.empty"), tone: .invite)
    }

    private var digestStatus: CabinetTileStatus {
        guard digest.isEnabled else {
            return CabinetTileStatus(text: String(localized: "cabinet.digest.off"), tone: .neutral)
        }

        let time = DateFormat.displayTime(DateFormat.storageTime(minutesOfDay: digest.time.minutesOfDay))

        return CabinetTileStatus(text: String(localized: "cabinet.digest.on \(time)"), tone: .active)
    }

    private func bookingText(count: Int) -> String {
        count == 0
            ? String(localized: "cabinet.booking.on")
            : String(localized: "cabinet.booking.recent \(count)")
    }

    private func servicesStatus(count: Int) -> CabinetTileStatus {
        count == 0
            ? CabinetTileStatus(text: String(localized: "cabinet.services.empty"), tone: .invite)
            : CabinetTileStatus(text: String(localized: "cabinet.services.count \(count)"), tone: .neutral)
    }

    private func plansStatus(count: Int) -> CabinetTileStatus {
        let text = count == 0
            ? String(localized: "cabinet.plans.empty")
            : String(localized: "cabinet.plans.count \(count)")

        return CabinetTileStatus(text: text, tone: .neutral)
    }
}
