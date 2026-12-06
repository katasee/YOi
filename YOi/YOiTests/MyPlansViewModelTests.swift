import Testing
@testable import YOi

@MainActor
struct MyPlansViewModelTests {
    @Test func observeSortsByName() async {
        let repository = FakeEventTemplateRepository(templates: [
            template("y", "yoga"), template("g", "Gym"), template("c", "coffee"),
        ])
        let viewModel = makeViewModel(repository)
        let listening = Task { await viewModel.observeTemplates() }
        defer { listening.cancel() }

        await eventually { viewModel.hasLoaded }

        #expect(viewModel.templates.map(\.name) == ["coffee", "Gym", "yoga"])
    }

    @Test func failedListenerClearsTemplates() async {
        let repository = FakeEventTemplateRepository(templates: [template("y", "Yoga")])
        let viewModel = makeViewModel(repository)
        let listening = Task { await viewModel.observeTemplates() }
        defer { listening.cancel() }

        await eventually { viewModel.templates.count == 1 }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.templates.isEmpty)
    }

    @Test func addWritesTemplate() {
        let repository = FakeEventTemplateRepository()
        let viewModel = makeViewModel(repository)

        viewModel.add(EventTemplate(emoji: "🧘", name: "Yoga"))

        #expect(repository.templates.map(\.name) == ["Yoga"])
        #expect(viewModel.failure == nil)
    }

    @Test func failedAddReportsSave() {
        let repository = FakeEventTemplateRepository()
        repository.failsWrites = true
        let viewModel = makeViewModel(repository)

        viewModel.add(EventTemplate(emoji: "🧘", name: "Yoga"))

        #expect(viewModel.failure == .save)
        #expect(repository.templates.isEmpty)
    }

    @Test func deleteRemovesTemplate() {
        let yoga = template("y", "Yoga")
        let repository = FakeEventTemplateRepository(templates: [yoga, template("g", "Gym")])
        let viewModel = makeViewModel(repository)

        viewModel.delete(yoga)

        #expect(repository.templates.map(\.id) == ["g"])
        #expect(viewModel.failure == nil)
    }

    @Test func failedDeleteReportsDelete() {
        let yoga = template("y", "Yoga")
        let repository = FakeEventTemplateRepository(templates: [yoga])
        repository.failsWrites = true
        let viewModel = makeViewModel(repository)

        viewModel.delete(yoga)

        #expect(viewModel.failure == .delete)
        #expect(repository.templates.count == 1)
    }

    @Test func templateWithoutIdDeletesNothing() {
        let repository = FakeEventTemplateRepository(templates: [template("y", "Yoga")])
        let viewModel = makeViewModel(repository)

        viewModel.delete(EventTemplate(emoji: "🧘", name: "Yoga"))

        #expect(repository.templates.count == 1)
        #expect(viewModel.failure == nil)
    }

    private func template(_ id: String, _ name: String) -> EventTemplate {
        EventTemplate(id: id, emoji: "🧘", name: name)
    }

    private func makeViewModel(_ repository: FakeEventTemplateRepository) -> MyPlansViewModel {
        MyPlansViewModel(templateRepository: repository, eventRepository: FakeEventRepository())
    }
}
