import Foundation

#if DEBUG
final class FakeServiceRepository: ServiceRepository {
    private let collection: FakeCollection<Service>

    init(services: [Service] = []) {
        collection = FakeCollection(services)
    }

    var services: [Service] {
        collection.elements
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    func observeServices() -> AsyncThrowingStream<[Service], Error> {
        collection.observe { $0 }
    }

    func add(_ service: Service) async throws -> String {
        let id = service.id ?? UUID().uuidString
        var stored = service
        stored.id = id
        try collection.write { $0.append(stored) }

        return id
    }

    func update(_ service: Service) async throws {
        try collection.write { services in
            guard
                let id = service.id,
                let index = services.firstIndex(where: { $0.id == id })
            else { return }

            services[index] = service
        }
    }

    func delete(id: String) async throws {
        try collection.write { $0.removeAll { $0.id == id } }
    }

    func reorder(ids: [String]) throws {
        try collection.write { services in
            for (position, id) in ids.enumerated() {
                guard let index = services.firstIndex(where: { $0.id == id }) else { continue }

                services[index].position = position
            }
        }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
