import Foundation

#if DEBUG
final class FakeMessageTemplateRepository: MessageTemplateRepository {
    private let collection: FakeCollection<MessageTemplate>
    private(set) var saved: [MessageTemplate] = []

    init(template: MessageTemplate = MessageTemplate()) {
        collection = FakeCollection([template])
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    func observe() -> AsyncThrowingStream<MessageTemplate, Error> {
        collection.observe { $0.first ?? MessageTemplate() }
    }

    func save(_ template: MessageTemplate) throws {
        try collection.write { $0 = [template] }
        saved.append(template)
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
