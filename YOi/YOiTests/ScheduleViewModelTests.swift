import Foundation
import Testing
@testable import YOi

@MainActor
struct ScheduleViewModelTests {
    enum Listener: CaseIterable {
        case slots, plans, templates, clients, services, messageTemplate
    }

    private let now = TestDate.make(2026, 12, 10, 12)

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
