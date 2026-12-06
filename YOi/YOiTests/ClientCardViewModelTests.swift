import Foundation
import Testing
@testable import YOi

@MainActor
struct ClientCardViewModelTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func cardShowsLoadedClient() async {
        let viewModel = makeViewModel()
        let listening = Task { await viewModel.observeClient() }
        defer { listening.cancel() }

        await eventually { viewModel.card != nil }

        #expect(viewModel.card?.title == "Anna")
    }

    @Test func deletedClientClosesCard() async throws {
        let clients = FakeClientRepository(clients: [anna])
        let viewModel = makeViewModel(clients: clients)
        let listening = Task { await viewModel.observeClient() }
        defer { listening.cancel() }

        await eventually { viewModel.card != nil }
        try await clients.delete(id: "anna")
        await eventually { viewModel.isDeleted }

        #expect(viewModel.isDeleted)
    }

    @Test func missingClientIsNotDeleted() async {
        let viewModel = makeViewModel(clientId: "unknown")
        let listening = Task { await viewModel.observeClient() }
        defer { listening.cancel() }

        await settle()

        #expect(viewModel.card == nil)
        #expect(viewModel.isDeleted == false)
    }

    @Test func visitsKeepOnlyThisClient() async throws {
        let slots = FakeSlotRepository(slots: [
            slot("2026-12-01", client: "anna"), slot("2026-12-20", client: "anna"),
            slot("2026-12-02", client: "olha"),
        ])
        let viewModel = makeViewModel(slots: slots)

        #expect(viewModel.visits(now: now, currency: .pln) == nil)

        let listening = Task { await viewModel.observeVisits() }
        defer { listening.cancel() }

        await eventually { viewModel.visits(now: now, currency: .pln) != nil }
        let visits = try #require(viewModel.visits(now: now, currency: .pln))

        #expect(visits.planned.map(\.id) == ["2026-12-20_1000"])
        #expect(visits.history.map(\.id) == ["2026-12-01_1000"])
    }

    @Test func failedVisitsListenerDropsVisits() async {
        let slots = FakeSlotRepository(slots: [slot("2026-12-01", client: "anna")])
        let viewModel = makeViewModel(slots: slots)
        let listening = Task { await viewModel.observeVisits() }
        defer { listening.cancel() }

        await eventually { viewModel.visits(now: now, currency: .pln) != nil }
        slots.failListeners()
        await eventually { viewModel.visits(now: now, currency: .pln) == nil }

        #expect(viewModel.visits(now: now, currency: .pln) == nil)
    }

    @Test func editFormWaitsForClient() async throws {
        let viewModel = makeViewModel()

        #expect(viewModel.makeEditFormViewModel() == nil)

        let listening = Task { await viewModel.observeClient() }
        defer { listening.cancel() }

        await eventually { viewModel.card != nil }
        let form = try #require(viewModel.makeEditFormViewModel())

        #expect(form.fields.name == "Anna")

        form.fields.instagram = "kate"

        #expect(form.errors.instagram == .duplicateHandle)
    }

    private var anna: Client {
        Client(
            id: "anna",
            name: "Anna",
            instagram: "anna.nails",
            createdAt: TestDate.make(2026, 11, 1)
        )
    }

    private func slot(_ date: String, client: String) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: "10:00"),
            date: date,
            time: "10:00",
            clientId: client
        )
    }

    private func makeViewModel(
        clientId: String = "anna",
        clients: FakeClientRepository? = nil,
        slots: FakeSlotRepository = FakeSlotRepository()
    ) -> ClientCardViewModel {
        ClientCardViewModel(
            clientId: clientId,
            takenHandles: ["anna.nails", "kate"],
            clientRepository: clients ?? FakeClientRepository(clients: [anna]),
            slotRepository: slots
        )
    }
}
