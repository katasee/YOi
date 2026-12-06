import Foundation

#if DEBUG
final class FakeEventTemplateRepository: EventTemplateRepository {
    private let collection: FakeCollection<EventTemplate>

    init(templates: [EventTemplate] = []) {
        collection = FakeCollection(templates)
    }

    var templates: [EventTemplate] {
        collection.elements
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    func observeTemplates() -> AsyncThrowingStream<[EventTemplate], Error> {
        collection.observe { $0 }
    }

    func observeTemplate(id: String) -> AsyncThrowingStream<EventTemplate?, Error> {
        collection.observe { templates in templates.first { $0.id == id } }
    }

    func add(_ template: EventTemplate) throws {
        var stored = template
        stored.id = template.id ?? UUID().uuidString
        try collection.write { $0.append(stored) }
    }

    func update(_ template: EventTemplate) throws {
        try collection.write { templates in
            guard let index = templates.firstIndex(where: { $0.id == template.id }) else { return }

            templates[index] = template
        }
    }

    func delete(id: String) throws {
        try collection.write { $0.removeAll { $0.id == id } }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
