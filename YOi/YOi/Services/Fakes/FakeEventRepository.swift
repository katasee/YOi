import Foundation

#if DEBUG
final class FakeEventRepository: EventRepository {
    private let collection: FakeCollection<PlanEvent>

    init(events: [PlanEvent] = []) {
        collection = FakeCollection(events)
    }

    var events: [PlanEvent] {
        collection.elements
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    func observeEvents() -> AsyncThrowingStream<[PlanEvent], Error> {
        collection.observe { $0 }
    }

    func add(_ events: [PlanEvent]) throws {
        let stored = events.map { event in
            var stored = event
            stored.id = event.id ?? UUID().uuidString
            return stored
        }
        try collection.write { $0.append(contentsOf: stored) }
    }

    func update(_ event: PlanEvent) throws {
        try collection.write { events in
            guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }

            events[index] = event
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
