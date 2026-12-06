import Testing
@testable import YOi

@MainActor
struct ClientListViewModelTests {
    @Test func itemsAreNewestFirst() async {
        let viewModel = await loaded(FakeClientRepository(clients: clients))

        #expect(viewModel.items.map(\.id) == ["kate", "olha", "anna"])
        #expect(viewModel.totalCount == 3)
    }

    @Test(arguments: [
        ("Anna", ["anna"]), ("@kate", ["kate"]), ("050 123", ["olha"]),
        ("   ", ["kate", "olha", "anna"]),
    ])
    func searchFiltersItemsNotTotal(query: String, expected: [String]) async {
        let viewModel = await loaded(FakeClientRepository(clients: clients))

        viewModel.searchText = query

        #expect(viewModel.items.map(\.id) == expected)
        #expect(viewModel.totalCount == 3)
    }

    @Test func failedListenerClearsClients() async {
        let repository = FakeClientRepository(clients: clients)
        let viewModel = ClientListViewModel(clientRepository: repository, slotRepository: FakeSlotRepository())
        let listening = Task { await viewModel.observeClients() }
        defer { listening.cancel() }

        await eventually { viewModel.totalCount == 3 }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.totalCount == 0)
    }

    @Test func addingWaitsForALoadedList() async {
        let repository = FakeClientRepository(clients: clients)
        let viewModel = ClientListViewModel(clientRepository: repository, slotRepository: FakeSlotRepository())

        #expect(viewModel.canAddClient == false)

        let listening = Task { await viewModel.observeClients() }
        defer { listening.cancel() }

        await eventually { viewModel.canAddClient }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.canAddClient == false)
    }

    @Test func addFormKnowsHandlesAndNewestCountry() async {
        let viewModel = await loaded(FakeClientRepository(clients: clients))

        let form = viewModel.makeAddFormViewModel()

        #expect(form.fields.country == .ukraine)

        form.fields.instagram = "anna.nails"

        #expect(form.errors.instagram == .duplicateHandle)
    }

    private var clients: [Client] {
        [
            client("anna", name: "Anna", instagram: "anna.nails", phone: "+48600123456", day: 1),
            client("olha", name: "Olha", phone: "+380501234567", day: 2),
            client("kate", instagram: "kate", day: 3),
        ]
    }

    private func client(
        _ id: String,
        name: String? = nil,
        instagram: String? = nil,
        phone: String? = nil,
        day: Int
    ) -> Client {
        Client(
            id: id,
            name: name,
            instagram: instagram,
            phone: phone,
            createdAt: TestDate.make(2026, 11, day)
        )
    }

    private func loaded(_ repository: FakeClientRepository) async -> ClientListViewModel {
        let viewModel = ClientListViewModel(clientRepository: repository, slotRepository: FakeSlotRepository())
        let listening = Task { await viewModel.observeClients() }

        await eventually { viewModel.hasLoaded }
        listening.cancel()

        return viewModel
    }
}
