import Foundation
import Testing
@testable import YOi

@MainActor
struct CabinetViewModelTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let services = FakeServiceRepository()
    private let templates = FakeEventTemplateRepository()
    private let page = FakeBookingPageRepository()
    private let notifications = FakeBookingNotificationRepository(notifications: [
        BookingNotification(
            id: "new",
            clientId: "olena",
            clientName: "Олена",
            serviceName: "Стрижка",
            date: "2026-12-30",
            time: "14:00",
            createdAt: TestDate.make(2026, 12, 28),
            isSeen: true
        ),
    ])
    private let deviceCalendar = FakeDeviceCalendarRepository()
    private let scheduler = FakeNotificationScheduler()

    @Test func nothingIsClaimedBeforeLoading() {
        let state = makeViewModel().state(currency: .pln)

        #expect(state.income == nil)
        #expect(state.statuses[.services] == nil)
        #expect(state.statuses[.plans] == nil)
        #expect(isUnknown(state.booking))
    }

    @Test func incomeComesFromTheCurrentMonth() async {
        let today = DateFormat.date.string(from: StatsCalculator.monthStart(containing: .now))
        let stats = StatsViewModel(
            slotRepository: FakeSlotRepository(slots: [
                Slot(date: today, time: "00:00", clientId: "anna", servicePrice: 450),
            ]),
            summaryRepository: FakeMonthlySummaryRepository()
        )
        let viewModel = makeViewModel(stats: stats)
        let observing = Task { await stats.observeSlots() }
        defer { observing.cancel() }

        await eventually { viewModel.state(currency: .pln).income != nil }

        let amount = viewModel.state(currency: .pln).income?.amountLabel
        #expect(amount == ServiceFormat.price(450, currency: .pln))
    }

    @Test func servicesAreCountedThenBlankAfterAFailure() async throws {
        let viewModel = makeViewModel()
        let observing = Task { await viewModel.observeServices() }

        await eventually { status(.services, viewModel)?.tone == .invite }
        #expect(status(.services, viewModel)?.text == String(localized: "cabinet.services.empty"))

        _ = try await services.add(Service(name: "Manicure", price: 450))
        _ = try await services.add(Service(name: "Old", price: 100, isActive: false))
        await eventually {
            status(.services, viewModel)?.text == String(localized: "cabinet.services.count \(2)")
        }
        #expect(status(.services, viewModel)?.tone == .neutral)

        services.failListeners()
        await observing.value

        #expect(status(.services, viewModel) == nil)
    }

    @Test func plansAreCountedThenBlankAfterAFailure() async throws {
        let viewModel = makeViewModel()
        let observing = Task { await viewModel.observeTemplates() }

        await eventually {
            status(.plans, viewModel)?.text == String(localized: "cabinet.plans.empty")
        }

        try templates.add(EventTemplate(emoji: "🏋️", name: "Gym"))
        await eventually {
            status(.plans, viewModel)?.text == String(localized: "cabinet.plans.count \(1)")
        }

        templates.failListeners()
        await observing.value

        #expect(status(.plans, viewModel) == nil)
    }

    @Test func bookingFollowsThePage() async {
        let viewModel = makeViewModel()
        let observing = Task { await viewModel.observePage() }

        await eventually { isOff(booking(viewModel)) }

        page.push(BookingPage(isEnabled: true, slug: "anna", displayName: "Anna"))
        await eventually { viewModel.bookingLink == URL(string: "https://getyoi.app/book/anna") }
        #expect(isOff(booking(viewModel)) == false)

        page.push(BookingPage(isEnabled: false, slug: "anna", displayName: "Anna"))
        await eventually { isOff(booking(viewModel)) }

        page.failListeners()
        await observing.value

        #expect(isUnknown(booking(viewModel)))
    }

    @Test func bookingCountsTheWeek() async {
        page.push(BookingPage(isEnabled: true, slug: "anna", displayName: "Anna"))
        let feed = BookingNotificationFeed(repository: notifications)
        let viewModel = makeViewModel(feed: feed)
        let observing = Task { await viewModel.observePage() }
        defer { observing.cancel() }

        await eventually { viewModel.bookingLink != nil }
        #expect(bookingText(viewModel) == nil)

        let listening = Task { await feed.observe() }
        defer { listening.cancel() }

        await eventually { bookingText(viewModel) == String(localized: "cabinet.booking.recent \(1)") }
    }

    @Test func bookingWithoutNewOnesIsOn() async {
        page.push(BookingPage(isEnabled: true, slug: "anna", displayName: "Anna"))
        let feed = BookingNotificationFeed(repository: FakeBookingNotificationRepository())
        let viewModel = makeViewModel(feed: feed)
        let observing = Task { await viewModel.observePage() }
        defer { observing.cancel() }
        let listening = Task { await feed.observe() }
        defer { listening.cancel() }

        await eventually { bookingText(viewModel) == String(localized: "cabinet.booking.on") }
    }

    @Test func calendarIsNamedOnceConnected() async {
        let calendar = DeviceCalendar(repository: deviceCalendar, defaults: defaults)
        let viewModel = makeViewModel(calendars: [calendar])
        #expect(status(.calendars, viewModel)?.tone == .invite)

        _ = await calendar.connect()

        #expect(status(.calendars, viewModel)?.text == "iPhone")
        #expect(status(.calendars, viewModel)?.tone == .active)
    }

    @Test func lostCalendarAccessIsNotAnInvitation() async {
        let calendar = DeviceCalendar(repository: deviceCalendar, defaults: defaults)
        _ = await calendar.connect()
        deviceCalendar.access = .denied

        let viewModel = makeViewModel(
            calendars: [DeviceCalendar(repository: deviceCalendar, defaults: defaults)]
        )

        #expect(status(.calendars, viewModel)?.text == String(localized: "calendars.status.denied"))
        #expect(status(.calendars, viewModel)?.tone == .neutral)
    }

    @Test func digestShowsItsTime() async {
        let digest = makeDigest()
        let viewModel = makeViewModel(digest: digest)
        #expect(status(.digest, viewModel)?.text == String(localized: "cabinet.digest.off"))

        await digest.enable()
        digest.setTime(ClockTime(minutesOfDay: 1200))

        let time = DateFormat.displayTime("20:00")
        #expect(status(.digest, viewModel)?.text == String(localized: "cabinet.digest.on \(time)"))
        #expect(status(.digest, viewModel)?.tone == .active)
    }

    private func makeDigest() -> MorningDigest {
        MorningDigest(
            scheduler: scheduler,
            slotRepository: FakeSlotRepository(),
            eventRepository: FakeEventRepository(),
            clientRepository: FakeClientRepository(),
            defaults: defaults
        )
    }

    private func makeViewModel(
        stats: StatsViewModel? = nil,
        feed: BookingNotificationFeed? = nil,
        digest: MorningDigest? = nil,
        calendars: [any CalendarSourceControl] = []
    ) -> CabinetViewModel {
        CabinetViewModel(
            serviceRepository: services,
            templateRepository: templates,
            pageRepository: page,
            stats: stats ?? StatsViewModel(
                slotRepository: FakeSlotRepository(),
                summaryRepository: FakeMonthlySummaryRepository()
            ),
            feed: feed ?? BookingNotificationFeed(repository: notifications),
            digest: digest ?? makeDigest(),
            calendars: calendars,
            now: { TestDate.make(2026, 12, 31) }
        )
    }

    private func status(_ tile: CabinetTile, _ viewModel: CabinetViewModel) -> CabinetTileStatus? {
        viewModel.state(currency: .pln).statuses[tile]
    }

    private func booking(_ viewModel: CabinetViewModel) -> CabinetBooking {
        viewModel.state(currency: .pln).booking
    }

    private func bookingText(_ viewModel: CabinetViewModel) -> String? {
        guard case .on(_, let text) = booking(viewModel) else { return nil }

        return text
    }

    private func isOff(_ booking: CabinetBooking) -> Bool {
        if case .off = booking { true } else { false }
    }

    private func isUnknown(_ booking: CabinetBooking) -> Bool {
        if case .unknown = booking { true } else { false }
    }
}
