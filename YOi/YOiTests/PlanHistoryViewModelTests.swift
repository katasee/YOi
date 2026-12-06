import Foundation
import Testing
@testable import YOi

@MainActor
struct PlanHistoryViewModelTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func observeTemplateLoadsIt() async {
        let viewModel = makeViewModel()
        let listening = Task { await viewModel.observeTemplate() }
        defer { listening.cancel() }

        await eventually { viewModel.template != nil }

        #expect(viewModel.template?.name == "Yoga")
        #expect(viewModel.isDeleted == false)
    }

    @Test func deletedTemplateClosesHistory() async throws {
        let templates = FakeEventTemplateRepository(templates: [yoga])
        let viewModel = makeViewModel(templates: templates)
        let listening = Task { await viewModel.observeTemplate() }
        defer { listening.cancel() }

        await eventually { viewModel.template != nil }
        try templates.delete(id: "t1")
        await eventually { viewModel.isDeleted }

        #expect(viewModel.template?.name == "Yoga")
    }

    @Test func missingTemplateIsNotDeleted() async throws {
        let templates = FakeEventTemplateRepository()
        let viewModel = makeViewModel(templateId: "unknown", templates: templates)
        let listening = Task { await viewModel.observeTemplate() }
        defer { listening.cancel() }

        await settle()

        #expect(viewModel.template == nil)
        #expect(viewModel.isDeleted == false)

        try templates.add(EventTemplate(id: "unknown", emoji: "🧘", name: "Yoga"))
        await eventually { viewModel.template != nil }

        #expect(viewModel.isDeleted == false)
    }

    @Test func failedTemplateListenerShowsFailure() async {
        let templates = FakeEventTemplateRepository(templates: [yoga])
        let viewModel = makeViewModel(templates: templates)
        let listening = Task { await viewModel.observeTemplate() }
        defer { listening.cancel() }

        await eventually { viewModel.template != nil }
        templates.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.template == nil)
    }

    @Test func templateDeletedWhileFailedClosesHistoryOnReattach() async throws {
        let templates = FakeEventTemplateRepository(templates: [yoga])
        let viewModel = makeViewModel(templates: templates)
        let failed = Task { await viewModel.observeTemplate() }

        await eventually { viewModel.template != nil }
        templates.failListeners()
        await failed.value
        try templates.delete(id: "t1")

        let listening = Task { await viewModel.observeTemplate() }
        defer { listening.cancel() }

        await eventually { viewModel.isDeleted }
    }

    @Test func historyKeepsOnlyThisTemplate() async throws {
        let events = FakeEventRepository(events: [
            event("past", template: "t1", date: "2026-12-01"),
            event("planned", template: "t1", date: "2026-12-20"),
            event("other", template: "t2", date: "2026-12-02"),
        ])
        let viewModel = makeViewModel(events: events)

        #expect(viewModel.history(now: now) == nil)

        let listening = Task { await viewModel.observeEvents() }
        defer { listening.cancel() }

        await eventually { viewModel.history(now: now) != nil }
        let history = try #require(viewModel.history(now: now))

        #expect(history.planned.map(\.id) == ["planned"])
        #expect(history.history.map(\.id) == ["past"])
    }

    @Test func failedEventListenerHidesHistory() async {
        let events = FakeEventRepository(events: [event("past", template: "t1", date: "2026-12-01")])
        let viewModel = makeViewModel(events: events)
        let template = Task { await viewModel.observeTemplate() }
        let history = Task { await viewModel.observeEvents() }
        defer { template.cancel() }

        await eventually { viewModel.template != nil && viewModel.history(now: now) != nil }
        events.failListeners()
        await history.value

        #expect(viewModel.hasFailed)
        #expect(viewModel.template == nil)
        #expect(viewModel.history(now: now) == nil)

        let retried = Task { await viewModel.observeEvents() }
        defer { retried.cancel() }

        await eventually { viewModel.hasFailed == false }

        #expect(viewModel.template != nil)
    }

    @Test func saveUpdatesTemplate() {
        let templates = FakeEventTemplateRepository(templates: [yoga])
        let viewModel = makeViewModel(templates: templates)
        var renamed = yoga
        renamed.name = "Pilates"

        viewModel.save(renamed)

        #expect(templates.templates.map(\.name) == ["Pilates"])
        #expect(viewModel.failure == nil)
    }

    @Test func failedSaveReportsSave() {
        let templates = FakeEventTemplateRepository(templates: [yoga])
        templates.failsWrites = true
        let viewModel = makeViewModel(templates: templates)
        var renamed = yoga
        renamed.name = "Pilates"

        viewModel.save(renamed)

        #expect(viewModel.failure == .save)
        #expect(templates.templates.map(\.name) == ["Yoga"])
    }

    private var yoga: EventTemplate {
        EventTemplate(id: "t1", emoji: "🧘", name: "Yoga")
    }

    private func event(
        _ id: String,
        template: String,
        date: String
    ) -> PlanEvent {
        PlanEvent(
            id: id,
            date: date,
            startTime: "10:00",
            endTime: "11:00",
            templateId: template,
            emoji: "🧘",
            name: "Yoga"
        )
    }

    private func makeViewModel(
        templateId: String = "t1",
        templates: FakeEventTemplateRepository? = nil,
        events: FakeEventRepository = FakeEventRepository()
    ) -> PlanHistoryViewModel {
        PlanHistoryViewModel(
            templateId: templateId,
            templateRepository: templates ?? FakeEventTemplateRepository(templates: [yoga]),
            eventRepository: events
        )
    }
}
