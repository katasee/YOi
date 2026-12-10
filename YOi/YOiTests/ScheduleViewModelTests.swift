import Foundation
import Testing
@testable import YOi

@MainActor
struct ScheduleViewModelTests {
    enum Listener: CaseIterable {
        case slots, plans, templates, clients, services, messageTemplate
    }

    private let now = TestDate.make(2026, 12, 10, 12)
    private let windowId = Slot.documentId(date: "2026-12-11", time: "10:00")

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
        let fixture = Fixture()
        let viewModel = fixture.viewModel
        let listening = [fixture.listen(.slots), fixture.listen(.plans)]
        defer { listening.forEach { $0.cancel() } }

        await eventually { viewModel.areSlotsReady }
        fixture.fail(.slots)
        fixture.fail(.plans)
        await eventually { viewModel.hasFailed }
        let reattached = fixture.listen(.slots)
        defer { reattached.cancel() }
        await settle()

        #expect(viewModel.hasFailed)
    }

    @Test func deleteRemovesTheWindow() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])

        fixture.viewModel.delete(id: windowId)

        #expect(fixture.slots.slots.isEmpty)
        #expect(fixture.toastCenter.message == nil)
    }

    @Test func failedDeleteReportsSave() {
        let fixture = Fixture(slots: [slot("2026-12-11", "10:00")])
        fixture.slots.failsWrites = true

        fixture.viewModel.delete(id: windowId)

        #expect(fixture.slots.slots.count == 1)
        #expect(showsSaveFailure(fixture.toastCenter))
    }

    @Test func failedPlanUpdateReportsSave() {
        let fixture = Fixture(plans: [plan("a", "2026-12-11", "09:00", "10:00")])
        fixture.events.failsWrites = true

        fixture.viewModel.updatePlan(plan("a", "2026-12-11", "11:00", "12:00"))

        #expect(fixture.events.events.map(\.startTime) == ["09:00"])
        #expect(showsSaveFailure(fixture.toastCenter))
    }

    @Test func failedPlanDeleteReportsSave() {
        let fixture = Fixture(plans: [plan("a", "2026-12-11", "09:00", "10:00")])
        fixture.events.failsWrites = true

        fixture.viewModel.deletePlan(id: "a")

        #expect(fixture.events.events.count == 1)
        #expect(showsSaveFailure(fixture.toastCenter))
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
            [windowId],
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
            [windowId],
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
            [windowId],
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

        fixture.viewModel.replaceWindows([windowId], moving: plan("a", "2026-12-11", "09:00", "12:00"))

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

        fixture.viewModel.replaceWindows([windowId], moving: plan("a", "2026-12-11", "09:00", "12:00"))

        #expect(fixture.events.events.map(\.startTime) == ["09:00"])
        #expect(fixture.slots.slots.count == 1)
        #expect(showsSaveFailure(fixture.toastCenter))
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
        #expect(showsSaveFailure(fixture.toastCenter))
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

    private func showsSaveFailure(_ toastCenter: ToastCenter) -> Bool {
        toastCenter.message?.text == ToastMessage.saveFailed.text && toastCenter.message?.style == .failure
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
        services: [Service] = []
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
            messageTemplateRepository: messageTemplates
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
