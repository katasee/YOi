import Foundation
import Testing
@testable import YOi

@MainActor
struct ClientFormViewModelTests {
    private let createdAt = TestDate.make(2026, 11, 1)

    @Test func emptySubmitAsksForNameOrHandle() async {
        let repository = FakeClientRepository()
        let viewModel = makeAdd(repository: repository)

        #expect(viewModel.errors.instagram == nil)

        let saved = await viewModel.submit()

        #expect(saved == false)
        #expect(viewModel.errors.instagram == .missingNameOrHandle)
        #expect(repository.clients.isEmpty)
    }

    @Test func duplicateHandleShowsBeforeSubmitAndBlocksSave() async {
        let repository = FakeClientRepository()
        let viewModel = makeAdd(takenHandles: ["anna"], repository: repository)
        viewModel.fields.instagram = "@Anna"

        #expect(viewModel.errors.instagram == .duplicateHandle)

        let saved = await viewModel.submit()

        #expect(saved == false)
        #expect(repository.clients.isEmpty)
    }

    @Test func editAllowsOwnHandleButNotAnothers() {
        let viewModel = makeEdit(client(), takenHandles: ["anna", "bella"])

        #expect(viewModel.errors.instagram == nil)

        viewModel.fields.instagram = "bella"

        #expect(viewModel.errors.instagram == .duplicateHandle)
    }

    @Test func incompletePhoneShowsOnlyAfterSubmit() async {
        let viewModel = makeAdd()
        viewModel.fields.name = "Anna"
        viewModel.fields.phone = "600 12"

        #expect(viewModel.errors.phone == nil)

        let saved = await viewModel.submit()

        #expect(saved == false)
        #expect(viewModel.errors.phone == .incompletePhone)
    }

    @Test func applyMasksNormalizes() {
        let viewModel = makeAdd()
        viewModel.fields.instagram = "@Anna.Nails"
        viewModel.fields.phone = "600123456"

        viewModel.applyMasks()

        #expect(viewModel.fields.instagram == "anna.nails")
        #expect(viewModel.fields.phone == "600 123 456")
    }

    @Test func addStoresCleanClient() async throws {
        let repository = FakeClientRepository()
        let viewModel = makeAdd(repository: repository)
        viewModel.fields.name = "  Anna "
        viewModel.fields.instagram = "anna"
        viewModel.fields.phone = "600 123 456"

        let saved = await viewModel.submit()

        #expect(saved)

        let stored = try #require(repository.clients.first)
        #expect(stored.name == "Anna")
        #expect(stored.instagram == "anna")
        #expect(stored.phone == "+48600123456")
        #expect(stored.id != nil)
        #expect(viewModel.savedClient?.id == stored.id)
    }

    @Test func emptyFieldsAreStoredAsNil() async throws {
        let repository = FakeClientRepository()
        let viewModel = makeAdd(repository: repository)
        viewModel.fields.name = "Anna"

        let saved = await viewModel.submit()

        #expect(saved)

        let stored = try #require(repository.clients.first)
        #expect(stored.instagram == nil)
        #expect(stored.phone == nil)
    }

    @Test func editClearsPhone() async throws {
        let existing = client(phone: "+48600123456")
        let repository = FakeClientRepository(clients: [existing])
        let viewModel = makeEdit(existing, repository: repository)
        viewModel.fields.phone = ""

        let saved = await viewModel.submit()

        #expect(saved)

        let stored = try #require(repository.clients.first)
        #expect(stored.phone == nil)
    }

    @Test func editLoadsUkrainianPhone() {
        let viewModel = makeEdit(client(phone: "+380501234567"))

        #expect(viewModel.fields.country == .ukraine)
        #expect(viewModel.fields.phone == "50 123 45 67")
    }

    @Test func editKeepsIdAndCreatedAt() async throws {
        let existing = client()
        let repository = FakeClientRepository(clients: [existing])
        let viewModel = makeEdit(existing, repository: repository)
        viewModel.fields.name = "Ann"

        let saved = await viewModel.submit()

        #expect(saved)

        let stored = try #require(repository.clients.first)
        #expect(stored.id == "c1")
        #expect(stored.name == "Ann")
        #expect(stored.createdAt == createdAt)
    }

    @Test func failedSaveShowsErrorAndRetryClearsIt() async {
        let repository = FakeClientRepository()
        repository.failsWrites = true
        let viewModel = makeAdd(repository: repository)
        viewModel.fields.name = "Anna"

        let failed = await viewModel.submit()

        #expect(failed == false)
        #expect(viewModel.errors.save == .saveFailed)
        #expect(repository.clients.isEmpty)

        repository.failsWrites = false
        let retried = await viewModel.submit()

        #expect(retried)
        #expect(viewModel.errors.save == nil)
        #expect(repository.clients.count == 1)
    }

    @Test func deleteRemovesClient() async {
        let existing = client()
        let repository = FakeClientRepository(clients: [existing])
        let viewModel = makeEdit(existing, repository: repository)

        let deleted = await viewModel.delete()

        #expect(deleted)
        #expect(repository.clients.isEmpty)
    }

    @Test func deleteDoesNothingWhenAdding() async {
        let viewModel = makeAdd()

        let deleted = await viewModel.delete()

        #expect(deleted == false)
    }

    @Test func failedDeleteKeepsClient() async {
        let existing = client()
        let repository = FakeClientRepository(clients: [existing])
        repository.failsWrites = true
        let viewModel = makeEdit(existing, repository: repository)

        let deleted = await viewModel.delete()

        #expect(deleted == false)
        #expect(viewModel.errors.save == .saveFailed)
        #expect(repository.clients.count == 1)
    }

    private func makeAdd(
        takenHandles: Set<String> = [],
        repository: FakeClientRepository = FakeClientRepository()
    ) -> ClientFormViewModel {
        ClientFormViewModel(
            takenHandles: takenHandles,
            phoneCountry: .poland,
            clientRepository: repository
        )
    }

    private func makeEdit(
        _ client: Client,
        takenHandles: Set<String> = [],
        repository: FakeClientRepository = FakeClientRepository()
    ) -> ClientFormViewModel {
        ClientFormViewModel(
            editing: client,
            fallbackCountry: .poland,
            takenHandles: takenHandles,
            clientRepository: repository
        )
    }

    private func client(phone: String? = nil) -> Client {
        Client(
            id: "c1",
            name: "Anna",
            instagram: "anna",
            phone: phone,
            createdAt: createdAt
        )
    }
}
