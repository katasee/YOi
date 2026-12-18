import Foundation

#if DEBUG
final class FakeClientRepository: ClientRepository {
    private let collection: FakeCollection<Client>

    init(clients: [Client] = []) {
        collection = FakeCollection(clients)
    }

    var clients: [Client] {
        collection.elements
    }

    var failsWrites: Bool {
        get { collection.failsWrites }
        set { collection.failsWrites = newValue }
    }

    var holdsSnapshots: Bool {
        get { collection.holdsSnapshots }
        set { collection.holdsSnapshots = newValue }
    }

    func observeClients() -> AsyncThrowingStream<[Client], Error> {
        collection.observe { $0 }
    }

    func observeClient(id: String) -> AsyncThrowingStream<Client?, Error> {
        collection.observe { clients in clients.first { $0.id == id } }
    }

    func add(_ client: Client) async throws -> String {
        var stored = client
        let id = client.id ?? UUID().uuidString
        stored.id = id
        try collection.write { $0.append(stored) }

        return id
    }

    func update(_ client: Client) async throws {
        try collection.write { clients in
            guard
                let id = client.id,
                let index = clients.firstIndex(where: { $0.id == id })
            else { return }

            clients[index] = client
        }
    }

    func delete(id: String) async throws {
        try collection.write { $0.removeAll { $0.id == id } }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
