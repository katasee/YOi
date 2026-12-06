import Testing
@testable import YOi

@MainActor
struct MyServicesViewModelTests {
    @Test func observeSortsByOrder() async {
        let repository = FakeServiceRepository(services: [
            service("c", "C", position: 1), service("d", "D", position: 0),
            service("b", "B", position: nil), service("a", "A", position: nil),
        ])
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.hasLoaded }

        #expect(viewModel.services.map(\.id) == ["a", "b", "d", "c"])
        #expect(viewModel.nextPosition == 2)
    }

    @Test func failedListenerClearsServices() async {
        let repository = FakeServiceRepository(services: twoServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.services.count == 2 }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.services.isEmpty)
        #expect(viewModel.hasLoaded)
    }

    @Test func observingAgainClearsFailure() async {
        let repository = FakeServiceRepository(services: twoServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let failed = Task { await viewModel.observeServices() }

        await eventually { viewModel.hasLoaded }
        repository.failListeners()
        await failed.value

        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.services.count == 2 }

        #expect(viewModel.hasFailed == false)
    }

    @Test func dropWritesNewOrder() async {
        let repository = FakeServiceRepository(services: threeServices)
        let viewModel = await loaded(repository)

        viewModel.beginReorder()
        viewModel.finishReorder(from: 0, to: 2)

        #expect(viewModel.services.map(\.id) == ["b", "c", "a"])
        #expect(positions(in: repository) == ["a": 2, "b": 0, "c": 1])
        #expect(viewModel.failure == nil)
    }

    @Test func failedDropReportsUpdate() async {
        let repository = FakeServiceRepository(services: threeServices)
        let viewModel = await loaded(repository)
        repository.failsWrites = true

        viewModel.beginReorder()
        viewModel.finishReorder(from: 0, to: 2)

        #expect(viewModel.failure == .update)
        #expect(positions(in: repository) == ["a": 0, "b": 1, "c": 2])
    }

    @Test func snapshotDuringReorderWaitsForDrop() async throws {
        let repository = FakeServiceRepository(services: threeServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.services.count == 3 }
        viewModel.beginReorder()
        try await repository.add(service("d", "D", position: 3))
        await settle()

        #expect(viewModel.services.count == 3)

        viewModel.finishReorder(from: 0, to: 0)
        await eventually { viewModel.services.count == 4 }
    }

    @Test func dropAfterFailedListenerKeepsEmptyList() async {
        let repository = FakeServiceRepository(services: threeServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.services.count == 3 }
        viewModel.beginReorder()
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        viewModel.finishReorder(from: 2, to: 0)

        #expect(viewModel.services.isEmpty)
        #expect(positions(in: repository) == ["a": 0, "b": 1, "c": 2])
    }

    @Test func dropAfterFailedListenerDropsDeferredSnapshot() async throws {
        let repository = FakeServiceRepository(services: threeServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }
        defer { listening.cancel() }

        await eventually { viewModel.services.count == 3 }
        viewModel.beginReorder()
        try await repository.add(service("d", "D", position: 3))
        await settle()
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        viewModel.finishReorder(from: 0, to: 0)

        #expect(viewModel.services.isEmpty)
    }

    @Test func toggleLegacyServiceStopsOffering() async throws {
        let legacy = service("a", "A", position: 0, isActive: nil)
        let repository = FakeServiceRepository(services: [legacy])
        let viewModel = MyServicesViewModel(serviceRepository: repository)

        await viewModel.toggleActive(legacy)
        let stopped = try #require(repository.services.first)

        #expect(stopped.isActive == false)

        await viewModel.toggleActive(stopped)

        #expect(repository.services.first?.isActive == true)
    }

    @Test func failedToggleReportsUpdateUntilDismissed() async {
        let repository = FakeServiceRepository(services: twoServices)
        repository.failsWrites = true
        let viewModel = MyServicesViewModel(serviceRepository: repository)

        await viewModel.toggleActive(twoServices[0])

        #expect(viewModel.failure == .update)
        #expect(repository.services.first?.isActive == true)

        viewModel.hasFailure = false

        #expect(viewModel.failure == nil)
    }

    @Test func deleteRemovesService() async {
        let repository = FakeServiceRepository(services: twoServices)
        let viewModel = MyServicesViewModel(serviceRepository: repository)

        await viewModel.delete(twoServices[0])

        #expect(repository.services.map(\.id) == ["b"])
        #expect(viewModel.failure == nil)
    }

    @Test func failedDeleteReportsDelete() async {
        let repository = FakeServiceRepository(services: twoServices)
        repository.failsWrites = true
        let viewModel = MyServicesViewModel(serviceRepository: repository)

        await viewModel.delete(twoServices[0])

        #expect(viewModel.failure == .delete)
        #expect(repository.services.count == 2)
    }

    private var twoServices: [Service] {
        [service("a", "A", position: 0), service("b", "B", position: 1)]
    }

    private var threeServices: [Service] {
        twoServices + [service("c", "C", position: 2)]
    }

    private func service(
        _ id: String,
        _ name: String,
        position: Int?,
        isActive: Bool? = true
    ) -> Service {
        Service(
            id: id,
            name: name,
            price: 100,
            isActive: isActive,
            position: position
        )
    }

    private func loaded(_ repository: FakeServiceRepository) async -> MyServicesViewModel {
        let viewModel = MyServicesViewModel(serviceRepository: repository)
        let listening = Task { await viewModel.observeServices() }

        await eventually { viewModel.hasLoaded }
        listening.cancel()

        return viewModel
    }

    private func positions(in repository: FakeServiceRepository) -> [String: Int] {
        Dictionary(uniqueKeysWithValues: repository.services.compactMap { service in
            service.id.flatMap { id in service.position.map { (id, $0) } }
        })
    }
}
