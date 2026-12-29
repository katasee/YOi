import Foundation
import Testing
@testable import YOi

@MainActor
private final class StubFeed: ExternalEventFeed {
    var events: [ExternalEvent] = []
    var unavailableSources: [CalendarSource] = []
}

@MainActor
private struct Fixture {
    let slots: FakeSlotRepository
    let events: FakeEventRepository
    let templates = FakeEventTemplateRepository()
    let clients: FakeClientRepository
    let services: FakeServiceRepository
    let messageTemplates = FakeMessageTemplateRepository()
    let toastCenter = ToastCenter()
    let viewModel: ScheduleViewModel

    init(
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        clients: [Client] = [],
        services: [Service] = [],
        eventFeeds: [ExternalEventFeed] = []
    ) {
        self.slots = FakeSlotRepository(slots: slots)
        events = FakeEventRepository(events: plans)
        self.clients = FakeClientRepository(clients: clients)
        self.services = FakeServiceRepository(services: services)
        viewModel = ScheduleViewModel(
            toastCenter: toastCenter,
            slotRepository: self.slots,
            clientRepository: self.clients,
            serviceRepository: self.services,
            templateRepository: templates,
            eventRepository: events,
            messageTemplateRepository: messageTemplates,
            eventFeeds: eventFeeds
        )
    }

    func listen() -> [Task<Void, Never>] {
        ScheduleViewModelTests.Listener.allCases.map(listen)
    }

    func listen(_ listener: ScheduleViewModelTests.Listener) -> Task<Void, Never> {
        let viewModel = viewModel

        return Task {
            switch listener {
            case .slots: await viewModel.observeSlots()
            case .plans: await viewModel.observePlans()
            case .templates: await viewModel.observeTemplates()
            case .clients: await viewModel.observeClients()
            case .services: await viewModel.observeServices()
            case .messageTemplate: await viewModel.observeMessageTemplate()
            }
        }
    }

    func fail(_ listener: ScheduleViewModelTests.Listener) {
        switch listener {
        case .slots: slots.failListeners()
        case .plans: events.failListeners()
        case .templates: templates.failListeners()
        case .clients: clients.failListeners()
        case .services: services.failListeners()
        case .messageTemplate: messageTemplates.failListeners()
        }
    }
}

@MainActor
struct ScheduleViewModelTests {
    enum Listener: CaseIterable {
        case slots, plans, templates, clients, services, messageTemplate
    }

    enum OnboardingData: CaseIterable {
        case nothing, pastWindow, upcomingWindow, upcomingBooking

        var steps: Set<OnboardingStep> {
            switch self {
            case .nothing, .pastWindow: []
            case .upcomingWindow: [.windows]
            case .upcomingBooking: [.windows, .booking]
            }
        }
    }

    private let now = TestDate.make(2026, 12, 10, 12)
    private let windowId = Slot.documentId(date: "2026-12-11", time: "10:00")

    private var freeWindow: ShownWindow {
        ShownWindow(slot("2026-12-11", "10:00"))
    }

    private var ownBookingWindow: ShownWindow {
        ShownWindow(slot("2026-12-11", "10:00", client: "b"))
    }

    private var onlineBooking: Slot {
        var booking = slot("2026-12-11", "10:00", client: "a")
        booking.bookedOnline = true

        return booking
    }

    @Test(arguments: Listener.allCases)
    func failedListenerHidesTheDay(_ listener: Listener) async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        let viewModel = fixture.viewModel
        viewModel.select(dayId: "2026-12-11")
        let listening = fixture.listen()
        defer { listening.forEach { $0.cancel() } }

        await eventually { viewModel.items(now: now, currency: .pln).count == 1 }
        fixture.fail(listener)
        await eventually { viewModel.hasFailed }

        #expect(viewModel.items(now: now, currency: .pln).isEmpty)
        #expect(viewModel.areSlotsReady == false)
    }

    @Test func itemsIncludeFeedEvents() {
        let feed = StubFeed()
        feed.events = [externalEvent(date: "2026-12-11")]
        let viewModel = Fixture(eventFeeds: [feed]).viewModel
        viewModel.select(dayId: "2026-12-11")

        #expect(viewModel.items(now: now, currency: .pln).map(\.id) == ["dentist"])
    }

    @Test func monthTableIncludesFeedEvents() {
        let feed = StubFeed()
        feed.events = [externalEvent(date: "2026-12-11")]
        let viewModel = Fixture(eventFeeds: [feed]).viewModel
        viewModel.select(dayId: "2026-12-11")

        let day = viewModel.monthTable(now: now, currency: .pln).days.first { $0.id == "2026-12-11" }

        #expect(day?.items.map(\.id) == ["dentist"])
    }

    @Test func fillMonthMarksEventDays() {
        let viewModel = viewModelWithFeedEvent()

        #expect(eventDays(viewModel.makeFillMonthViewModel(now: now).days.days(conflicts: [:])) == ["2026-12-11"])
    }

    @Test func addPlanMarksEventDays() {
        let viewModel = viewModelWithFeedEvent()
        let addPlan = viewModel.makeAddPlanViewModel(currency: .pln, now: now)

        #expect(eventDays(addPlan.days.days(conflicts: [:])) == ["2026-12-11"])
    }

    @Test func quickAddPlanMarksEventDays() throws {
        let viewModel = viewModelWithFeedEvent()
        let addPlan = try #require(viewModel.makeQuickAddPlanViewModel(currency: .pln, now: now))

        #expect(eventDays(addPlan.days.days(conflicts: [:])) == ["2026-12-11"])
    }

    @Test func jumpToDateMarksEventDays() {
        let viewModel = viewModelWithFeedEvent()

        #expect(eventDays(viewModel.makeJumpToDateViewModel(now: now).days) == ["2026-12-11"])
    }

    @Test func noFeedMarksNoEventDays() {
        let viewModel = Fixture().viewModel
        viewModel.select(dayId: "2026-12-11")

        #expect(eventDays(viewModel.makeJumpToDateViewModel(now: now).days).isEmpty)
    }

    @Test func unavailableSourcesComeFromFeed() {
        let feed = StubFeed()
        feed.unavailableSources = [.iPhone]
        let viewModel = Fixture(eventFeeds: [feed]).viewModel

        #expect(viewModel.unavailableSources == [.iPhone])
    }

    @Test func eventsComeFromEveryFeed() {
        let iPhone = StubFeed()
        iPhone.events = [externalEvent(date: "2026-12-11")]
        iPhone.unavailableSources = [.iPhone]
        let google = StubFeed()
        google.events = [externalEvent(date: "2026-12-11", id: "gym", source: .google)]
        google.unavailableSources = [.google]
        let viewModel = Fixture(eventFeeds: [iPhone, google]).viewModel
        viewModel.select(dayId: "2026-12-11")

        #expect(Set(viewModel.items(now: now, currency: .pln).map(\.id)) == ["dentist", "gym"])
        #expect(viewModel.unavailableSources == [.iPhone, .google])
    }

    @Test func failureStaysUntilTheFirstSnapshot() async throws {
        let fixture = Fixture()
        let viewModel = fixture.viewModel
        let failed = fixture.listen(.slots)
        defer { failed.cancel() }

        await eventually { viewModel.areSlotsReady }
        fixture.fail(.slots)
        await eventually { viewModel.hasFailed }
        fixture.slots.holdsSnapshots = true
        let reattached = fixture.listen(.slots)
        defer { reattached.cancel() }
        await settle()

        #expect(viewModel.hasFailed)

        try fixture.slots.add([slot("2026-12-11", "11:00")])
        await eventually { viewModel.hasFailed == false }
    }

    @Test func reattachedListenerClearsOnlyItsOwnFailure() async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        let viewModel = fixture.viewModel
        let listening = [fixture.listen(.slots), fixture.listen(.plans)]
        defer { listening.forEach { $0.cancel() } }

        await eventually { viewModel.areSlotsReady }
        fixture.fail(.slots)
        fixture.fail(.plans)
        await eventually { viewModel.hasFailed }
        let reattached = fixture.listen(.slots)
        defer { reattached.cancel() }
        await eventually { viewModel.makeBookClientViewModel(slotId: windowId) != nil }

        #expect(viewModel.hasFailed)
    }

    @Test func deleteRemovesTheWindow() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])

        fixture.viewModel.delete(freeWindow)

        #expect(fixture.slots.slots.isEmpty)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func failedDeleteReportsSave() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        fixture.slots.failsWrites = true

        fixture.viewModel.delete(freeWindow)

        #expect(fixture.slots.slots.count == 1)
        #expect(fixture.toastCenter.showsSaveFailure)
    }

    @Test func deletingAWindowShownFreeKeepsAnOnlineBooking() {
        let fixture = onlineBookingFixture

        fixture.viewModel.delete(freeWindow)

        #expect(fixture.slots.slots.map(\.clientId) == ["a"])
    }

    @Test func deletingHerOwnOfflineBookingKeepsAnOnlineOne() {
        let fixture = onlineBookingFixture

        fixture.viewModel.delete(ownBookingWindow)

        #expect(fixture.slots.slots.map(\.clientId) == ["a"])
    }

    @Test func deletingAWindowShownBookedRemovesIt() {
        let fixture = onlineBookingFixture

        fixture.viewModel.delete(ShownWindow(onlineBooking))

        #expect(fixture.slots.slots.isEmpty)
    }

    @Test(arguments: [(true, false, true), (false, false, false), (true, true, false)])
    func deletingOffersTheMessageOnlyForARemovedBooking(
        isShownBooked: Bool,
        fails: Bool,
        hasNotice: Bool
    ) async {
        let fixture = Fixture(
            slots: [slot("2026-12-11", "10:00", client: "a")],
            clients: [Client(id: "a", name: "Аня", instagram: "anya", createdAt: now)]
        )
        let viewModel = fixture.viewModel
        let listening = fixture.listen()
        defer { listening.forEach { $0.cancel() } }
        await eventually { viewModel.makeBookingActionsViewModel(slotId: windowId, now: now) != nil }
        fixture.slots.failsWrites = fails

        let shown = isShownBooked ? ShownWindow(slot("2026-12-11", "10:00", client: "a")) : freeWindow
        let notice = viewModel.delete(shown, now: now)

        #expect((notice != nil) == hasNotice)
        #expect(fixture.toastCenter.showsSaveFailure == fails)
    }

    @Test func deletingHerOwnBookingNeverTellsTheOnlineClientItIsCancelled() async {
        let fixture = Fixture(
            slots: [onlineBooking],
            clients: [Client(id: "a", name: "Аня", instagram: "anya", createdAt: now)]
        )
        let viewModel = fixture.viewModel
        let listening = fixture.listen()
        defer { listening.forEach { $0.cancel() } }
        await eventually { viewModel.makeBookingActionsViewModel(slotId: windowId, now: now) != nil }

        #expect(viewModel.delete(ownBookingWindow, now: now) == nil)
    }

    @Test func planKeepsABookingMadeWhileThePopupWasOpen() {
        let fixture = onlineBookingFixture

        _ = fixture.viewModel.replaceWindows(
            [freeWindow],
            with: [plan("a", "2026-12-11", "09:00", "12:00")]
        )

        #expect(fixture.slots.slots.map(\.clientId) == ["a"])
        #expect(fixture.events.events.count == 1)
    }

    @Test func failedPlanUpdateReportsSave() {
        let fixture = Fixture(plans: [plan("a", "2026-12-11", "09:00", "10:00")])
        fixture.events.failsWrites = true

        fixture.viewModel.updatePlan(plan("a", "2026-12-11", "11:00", "12:00"))

        #expect(fixture.events.events.map(\.startTime) == ["09:00"])
        #expect(fixture.toastCenter.showsSaveFailure)
    }

    @Test func failedPlanDeleteReportsSave() {
        let fixture = Fixture(plans: [plan("a", "2026-12-11", "09:00", "10:00")])
        fixture.events.failsWrites = true

        fixture.viewModel.deletePlan(id: "a")

        #expect(fixture.events.events.count == 1)
        #expect(fixture.toastCenter.showsSaveFailure)
    }

    @Test func addPlansReturnsSavedDates() {
        let fixture = Fixture()

        let notice = fixture.viewModel.addPlans([
            plan("a", "2026-12-11", "09:00", "10:00"), plan("b", "2026-12-12", "09:00", "10:00"),
        ])

        #expect(notice == AddedNotice(kind: .plans, outcome: .saved(dates: ["2026-12-11", "2026-12-12"])))
        #expect(fixture.events.events.count == 2)
    }

    @Test func addingNoPlansReturnsNothing() {
        let fixture = Fixture()

        #expect(fixture.viewModel.addPlans([]) == nil)
    }

    @Test func failedAddPlansReturnsFailed() {
        let fixture = Fixture()
        fixture.events.failsWrites = true

        let notice = fixture.viewModel.addPlans([plan("a", "2026-12-11", "09:00", "10:00")])

        #expect(notice == AddedNotice(kind: .plans, outcome: .failed))
        #expect(fixture.events.events.isEmpty)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func replaceWindowsDeletesThem() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])

        let notice = fixture.viewModel.replaceWindows(
            [freeWindow],
            with: [plan("a", "2026-12-11", "09:00", "12:00")]
        )

        #expect(notice == AddedNotice(kind: .plans, outcome: .saved(dates: ["2026-12-11"])))
        #expect(fixture.slots.slots.isEmpty)
        #expect(fixture.events.events.count == 1)
    }

    @Test func keptWindowSaysWindowsKept() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        fixture.slots.failsWrites = true

        let notice = fixture.viewModel.replaceWindows(
            [freeWindow],
            with: [plan("a", "2026-12-11", "09:00", "12:00")]
        )

        #expect(notice == AddedNotice(kind: .plans, outcome: .windowsKept))
        #expect(fixture.slots.slots.count == 1)
        #expect(fixture.events.events.count == 1)
    }

    @Test func failedPlanKeepsTheWindow() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        fixture.events.failsWrites = true

        let notice = fixture.viewModel.replaceWindows(
            [freeWindow],
            with: [plan("a", "2026-12-11", "09:00", "12:00")]
        )

        #expect(notice == AddedNotice(kind: .plans, outcome: .failed))
        #expect(fixture.slots.slots.count == 1)
    }

    @Test func movingAPlanOverWindowsDeletesThem() {
        let fixture = Fixture(
            slots: [slot("2026-12-11", "10:00")],
            plans: [plan("a", "2026-12-11", "14:00", "15:00")]
        )

        fixture.viewModel.replaceWindows([freeWindow], moving: plan("a", "2026-12-11", "09:00", "12:00"))

        #expect(fixture.events.events.map(\.startTime) == ["09:00"])
        #expect(fixture.slots.slots.isEmpty)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func failedMoveReportsSave() {
        let fixture = Fixture(
            slots: [slot("2026-12-11", "10:00")],
            plans: [plan("a", "2026-12-11", "14:00", "15:00")]
        )
        fixture.slots.failsWrites = true

        fixture.viewModel.replaceWindows([freeWindow], moving: plan("a", "2026-12-11", "09:00", "12:00"))

        #expect(fixture.events.events.map(\.startTime) == ["09:00"])
        #expect(fixture.slots.slots.count == 1)
        #expect(fixture.toastCenter.showsSaveFailure)
    }

    @Test func cutsTrimAndDeletePlans() throws {
        let fixture = Fixture(plans: overlappedPlans)

        fixture.viewModel.cutPlans(try replacement)

        #expect(fixture.events.events.map(\.id) == ["a"])
        #expect(fixture.events.events.map(\.endTime) == ["10:00"])
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func failedCutReportsSave() throws {
        let fixture = Fixture(plans: overlappedPlans)
        fixture.events.failsWrites = true

        fixture.viewModel.cutPlans(try replacement)

        #expect(fixture.events.events.map(\.endTime) == ["12:00", "11:00"])
        #expect(fixture.toastCenter.showsSaveFailure)
    }

    @Test func cutsAfterASavedNoticeKeepIt() throws {
        let fixture = Fixture(plans: overlappedPlans)
        let saved = AddedNotice(kind: .booking, outcome: .saved(dates: ["2026-12-11"]))

        let notice = fixture.viewModel.applyingCuts(try replacement, to: saved)

        #expect(notice == saved)
        #expect(fixture.events.events.map(\.endTime) == ["10:00"])
    }

    @Test func failedCutsSayPlansUncut() throws {
        let fixture = Fixture(plans: overlappedPlans)
        fixture.events.failsWrites = true
        let saved = AddedNotice(kind: .booking, outcome: .saved(dates: ["2026-12-11"]))

        let notice = fixture.viewModel.applyingCuts(try replacement, to: saved)

        #expect(notice == AddedNotice(kind: .booking, outcome: .plansUncut))
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func unsavedNoticeSkipsTheCuts() throws {
        let fixture = Fixture(plans: overlappedPlans)
        let failed = AddedNotice(kind: .booking, outcome: .failed)

        let notice = fixture.viewModel.applyingCuts(try replacement, to: failed)

        #expect(notice == failed)
        #expect(fixture.events.events.map(\.endTime) == ["12:00", "11:00"])
    }

    @Test func nearestFreeWindowSkipsPastAndBooked() async {
        let fixture = Fixture(slots: [
            slot("2026-12-10", "09:00"), slot("2026-12-11", "10:00", client: "a"),
            slot("2026-12-13", "09:00"), slot("2026-12-12", "10:00"),
        ])
        let viewModel = fixture.viewModel
        let listening = fixture.listen(.slots)
        defer { listening.cancel() }

        await eventually { viewModel.areSlotsReady }
        viewModel.showNearestFreeWindow(now: now)

        #expect(shownDay(viewModel) == "2026-12-12")
    }

    @Test func noFreeWindowKeepsTheDay() async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00", client: "a")])
        let viewModel = fixture.viewModel
        viewModel.select(dayId: "2026-12-15")
        let listening = fixture.listen(.slots)
        defer { listening.cancel() }

        await eventually { viewModel.areSlotsReady }
        viewModel.showNearestFreeWindow(now: now)

        #expect(shownDay(viewModel) == "2026-12-15")
    }

    @Test func firstFreeSlotIdSkipsBookedAndPast() async {
        let fixture = Fixture(slots: [
            slot("2026-12-10", "09:00"), slot("2026-12-10", "13:00", client: "a"), slot("2026-12-10", "15:00"),
        ])
        let viewModel = fixture.viewModel
        viewModel.select(dayId: "2026-12-10")
        let listening = fixture.listen(.slots)
        defer { listening.cancel() }

        await eventually { viewModel.items(now: now, currency: .pln).count == 3 }
        let items = viewModel.items(now: now, currency: .pln)

        #expect(viewModel.firstFreeSlotId(in: items) == Slot.documentId(date: "2026-12-10", time: "15:00"))
    }

    @Test(arguments: OnboardingData.allCases)
    func onboardingStepsFollowTheData(_ data: OnboardingData) async {
        let fixture = fixture(for: data)
        let viewModel = fixture.viewModel
        let listening = fixture.listen()
        defer { listening.forEach { $0.cancel() } }

        await eventually { viewModel.completedOnboardingSteps(now: now) == data.steps }

        #expect(viewModel.completedOnboardingSteps(now: now) == data.steps)
    }

    @Test func nearestFreeWindowOpensInTheWeekMode() async {
        let fixture = Fixture(slots: [
            slot("2026-12-10", "09:00"),
            slot("2026-12-11", "10:00", client: "a"),
            slot("2026-12-12", "10:00")
        ])
        let viewModel = fixture.viewModel
        let listening = fixture.listen()
        defer { listening.forEach { $0.cancel() } }
        await eventually { viewModel.areSlotsReady }
        viewModel.mode = .month

        viewModel.showNearestFreeWindow(now: now)

        #expect(viewModel.mode == .week)
        #expect(shownDay(viewModel) == "2026-12-12")
    }

    @Test func quickAddWaitsForSlotsAndTheLiveWindow() async throws {
        let fixture = Fixture()
        let viewModel = fixture.viewModel
        viewModel.select(dayId: "2026-12-10")

        #expect(viewModel.canQuickAdd(now: now) == false)

        let listening = fixture.listen(.slots)
        defer { listening.cancel() }
        await eventually { viewModel.areSlotsReady }

        #expect(viewModel.canQuickAdd(now: now))

        viewModel.selectedDate = try #require(DateFormat.calendar.date(
            byAdding: .day,
            value: -1,
            to: Slot.liveMonthsStartDate(now: now)
        ))

        #expect(viewModel.canQuickAdd(now: now) == false)
    }

    @Test func bookClientOnlyForAFreeWindow() async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00"), slot("2026-12-11", "12:00", client: "a")])
        let viewModel = fixture.viewModel
        let listening = fixture.listen(.slots)
        defer { listening.cancel() }

        await eventually { viewModel.areSlotsReady }

        #expect(viewModel.makeBookClientViewModel(slotId: windowId) != nil)
        #expect(viewModel.makeBookClientViewModel(slotId: Slot.documentId(date: "2026-12-11", time: "12:00")) == nil)
        #expect(viewModel.makeBookClientViewModel(slotId: "unknown") == nil)
    }

    @Test func bookingActionsWaitForClients() async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00", client: "a")], clients: [client("a")])
        let viewModel = fixture.viewModel
        let slots = fixture.listen(.slots)
        defer { slots.cancel() }

        await eventually { viewModel.areSlotsReady }

        #expect(viewModel.makeBookingActionsViewModel(slotId: windowId, now: now) == nil)

        let clients = fixture.listen(.clients)
        defer { clients.cancel() }

        await eventually { viewModel.makeBookingActionsViewModel(slotId: windowId, now: now) != nil }
    }

    @Test func quickAddPlanOnlyFromToday() {
        let viewModel = Fixture().viewModel

        viewModel.select(dayId: "2026-12-09")
        #expect(viewModel.makeQuickAddPlanViewModel(currency: .pln, now: now) == nil)

        viewModel.select(dayId: "2026-12-10")
        #expect(viewModel.makeQuickAddPlanViewModel(currency: .pln, now: now) != nil)
    }

    @Test(arguments: [
        ("2026-12-10", "2026-12-09"),
        ("2026-12-01", "2026-12-01"),
        ("2027-01-15", "2027-01-14"),
    ])
    func monthTableOpensJustAboveThePickedDay(picked: String, target: String) {
        let viewModel = Fixture().viewModel
        viewModel.mode = .month
        viewModel.select(dayId: picked)

        let table = viewModel.monthTable(now: now, currency: .pln)

        #expect(viewModel.monthScrollTarget(now: now) == target)
        #expect(table.days.contains { $0.id == picked })
    }

    @Test func monthTitleFollowsThePickedDay() {
        let viewModel = Fixture().viewModel
        viewModel.select(dayId: "2027-01-15")
        let weekTitle = viewModel.monthTitle(now: now)
        viewModel.mode = .month

        #expect(weekTitle == title(ofMonth: "2027-01-01"))
        #expect(viewModel.monthTitle(now: now) == weekTitle)
    }

    @Test func monthModeStopsAtTheEarliestMonth() {
        let earliest = DateFormat.date.string(from: MonthGrid(containing: Slot.historyStartDate(now: now)).start)
        let viewModel = Fixture().viewModel
        viewModel.mode = .month
        viewModel.select(dayId: "2020-05-20")

        #expect(viewModel.monthScrollTarget(now: now) == earliest)
        #expect(viewModel.monthTitle(now: now) == title(ofMonth: earliest))
    }

    @Test func monthArrowsLandOnTheFirstDayAndBackOnToday() {
        let viewModel = Fixture().viewModel
        viewModel.mode = .month
        viewModel.selectedDate = now

        viewModel.showNextMonth(now: now)
        let next = DateFormat.date.string(from: viewModel.selectedDate)
        viewModel.showPreviousMonth(now: now)

        #expect(next == "2027-01-01")
        #expect(viewModel.selectedDate == now)
    }

    @Test func previousMonthStopsAtTheEarliest() {
        let earliest = MonthGrid(containing: Slot.historyStartDate(now: now)).start
        let viewModel = Fixture().viewModel
        viewModel.mode = .month
        viewModel.selectedDate = earliest

        viewModel.showPreviousMonth(now: now)

        #expect(viewModel.canShowPreviousMonth(now: now) == false)
        #expect(viewModel.selectedDate == earliest)
    }

    private func title(ofMonth dayId: String) -> String? {
        DateFormat.date.date(from: dayId).map { DateFormat.monthYear.string(from: $0).capitalized }
    }

    private func fixture(for data: OnboardingData) -> Fixture {
        switch data {
        case .nothing: Fixture()
        case .pastWindow: Fixture(slots: [slot("2026-12-10", "09:00")])
        case .upcomingWindow: Fixture(slots: [slot("2026-12-10", "15:00")])
        case .upcomingBooking: Fixture(slots: [slot("2026-12-10", "15:00", client: "a")])
        }
    }

    private func shownDay(_ viewModel: ScheduleViewModel) -> String {
        DateFormat.date.string(from: viewModel.selectedDate)
    }

    private func client(_ id: String) -> Client {
        Client(id: id, name: "Олена", createdAt: now)
    }

    private var overlappedPlans: [PlanEvent] {
        [plan("a", "2026-12-11", "09:00", "12:00"), plan("b", "2026-12-11", "10:00", "11:00")]
    }

    private var replacement: WindowReplacement {
        get throws {
            let window = slot("2026-12-11", "10:00")
            let conflicts = overlappedPlans.map { WindowConflict(window: window, plan: $0, level: .overlap) }

            return try #require(WindowReplacement(conflicts))
        }
    }

    private var onlineBookingFixture: Fixture {
        Fixture(slots: [onlineBooking])
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String? = nil
    ) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time,
            clientId: client
        )
    }

    private func plan(
        _ id: String,
        _ date: String,
        _ start: String,
        _ end: String
    ) -> PlanEvent {
        PlanEvent(
            id: id,
            date: date,
            startTime: start,
            endTime: end,
            templateId: nil,
            emoji: "🥊",
            name: "Бокс"
        )
    }

    @Test func openingADayLeavesThePushedScreen() {
        let viewModel = Fixture().viewModel
        viewModel.mode = .month
        viewModel.destination = .notifications

        viewModel.openDay("2026-12-25")

        #expect(viewModel.destination == nil)
        #expect(viewModel.mode == .week)
        #expect(DateFormat.date.string(from: viewModel.selectedDate) == "2026-12-25")
    }

    @Test func openingADayCanKeepThePushedScreen() {
        let viewModel = Fixture().viewModel
        viewModel.destination = .clientCard("anna")

        viewModel.openDay("2026-12-25", keepsPushedScreen: true)

        #expect(viewModel.destination == .clientCard("anna"))
        #expect(DateFormat.date.string(from: viewModel.selectedDate) == "2026-12-25")
    }

    @Test func aNotificationPointsAtItsBooking() async {
        let fixture = Fixture(slots: [onlineBooking], clients: [client("a")])
        let viewModel = fixture.viewModel
        viewModel.destination = .notifications
        viewModel.openBooking(notification(client: "a"))

        let tasks = fixture.listen()
        defer { tasks.forEach { $0.cancel() } }
        await eventually { viewModel.isRequestedBookingReady }
        let shown = viewModel.takeRequestedBooking()

        #expect(shown == windowId)
        #expect(viewModel.destination == nil)
        #expect(viewModel.requestedBookingId == nil)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test(arguments: [true, false])
    func aPushKeepsThePushedScreenOnlyUnderAPopup(isUnderPopup: Bool) {
        let viewModel = Fixture().viewModel
        viewModel.destination = .notifications

        viewModel.openBooking(notification(client: "a").reference, keepsPushedScreen: isUnderPopup)

        #expect((viewModel.destination == .notifications) == isUnderPopup)
        #expect(viewModel.requestedBookingId == "n")
        #expect(DateFormat.date.string(from: viewModel.selectedDate) == "2026-12-11")
    }

    @Test func aNotificationWaitsForTheWindows() async {
        let fixture = Fixture(slots: [onlineBooking])
        let viewModel = fixture.viewModel
        viewModel.openBooking(notification(client: "a"))
        await viewModel.confirmRequestedBooking()
        let whileMissing = viewModel.isRequestedBookingReady

        let slots = fixture.listen(.slots)
        defer { slots.cancel() }
        await eventually { viewModel.isRequestedBookingReady }

        #expect(whileMissing == false)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func aBookingMadeWhileTheScheduleWasAwayIsNotGone() async throws {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")], clients: [client("a")])
        let viewModel = fixture.viewModel
        let earlier = fixture.listen()
        await eventually { viewModel.areSlotsReady }
        await settle()
        earlier.forEach { $0.cancel() }
        await settle()
        try fixture.slots.book(freeWindow, SlotBooking(guest: .client(id: "a"), service: nil))

        viewModel.openBooking(notification(client: "a"))
        await viewModel.confirmRequestedBooking()
        let onOldWindows = viewModel.isRequestedBookingReady

        let tasks = fixture.listen()
        defer { tasks.forEach { $0.cancel() } }
        await eventually { viewModel.isRequestedBookingReady }

        #expect(onOldWindows == false)
        #expect(fixture.toastCenter.message == nil)
        #expect(viewModel.takeRequestedBooking() == windowId)
    }

    @Test(arguments: [nil, "b"])
    func aCancelledOrReplacedBookingIsReportedGone(_ guest: String?) async {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00", client: guest)])
        let viewModel = fixture.viewModel
        viewModel.openBooking(notification(client: "a"))
        await viewModel.confirmRequestedBooking()

        #expect(viewModel.requestedBookingId == nil)
        #expect(fixture.toastCenter.message != nil)
        #expect(DateFormat.date.string(from: viewModel.selectedDate) == "2026-12-11")
    }

    @Test func aBookingIsShownOnceAFailedScheduleRecovers() async {
        let fixture = Fixture(slots: [onlineBooking], clients: [client("a")])
        let viewModel = fixture.viewModel
        let tasks = fixture.listen()
        defer { tasks.forEach { $0.cancel() } }
        await eventually { viewModel.areSlotsReady }
        fixture.fail(.slots)
        await eventually { viewModel.hasFailed }
        viewModel.openBooking(notification(client: "a"))
        await viewModel.confirmRequestedBooking()
        let whileFailed = viewModel.isRequestedBookingReady

        let retry = fixture.listen(.slots)
        defer { retry.cancel() }
        await eventually { viewModel.isRequestedBookingReady }

        #expect(whileFailed == false)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func pickingAnotherDayDropsTheWaitingBooking() async {
        let fixture = Fixture(slots: [onlineBooking], clients: [client("a")])
        let viewModel = fixture.viewModel
        viewModel.openBooking(notification(client: "a"))
        viewModel.select(dayId: "2026-12-20")

        let tasks = fixture.listen()
        defer { tasks.forEach { $0.cancel() } }
        await eventually { viewModel.isRequestedBookingReady }

        #expect(viewModel.takeRequestedBooking() == nil)
        #expect(viewModel.requestedBookingId == nil)
    }

    private func notification(client: String) -> BookingNotification {
        BookingNotification(
            id: "n",
            clientId: client,
            clientName: "Олена",
            serviceName: "Стрижка",
            date: "2026-12-11",
            time: "10:00",
            createdAt: now,
            isSeen: false
        )
    }

    private func viewModelWithFeedEvent() -> ScheduleViewModel {
        let feed = StubFeed()
        feed.events = [externalEvent(date: "2026-12-11")]
        let viewModel = Fixture(eventFeeds: [feed]).viewModel
        viewModel.select(dayId: "2026-12-11")

        return viewModel
    }

    private func eventDays(_ days: [MonthDay]) -> [String] {
        days.filter(\.hasEvents).map(\.id)
    }

    private func externalEvent(
        date: String,
        id: String = "dentist",
        source: CalendarSource = .iPhone
    ) -> ExternalEvent {
        ExternalEvent(
            id: id,
            title: "Dentist",
            date: date,
            timing: .timed(start: "10:30", end: "11:30"),
            calendarName: "Home",
            colorHex: "#FF9500",
            source: source
        )
    }
}
