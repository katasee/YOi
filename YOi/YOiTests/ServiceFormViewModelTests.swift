import Testing
@testable import YOi

@MainActor
struct ServiceFormViewModelTests {
    @Test(arguments: [
        ("", "100", false), ("   ", "100", false), ("Manicure", "", false),
        ("Manicure", "0", false), ("Manicure", "abc", false), ("Manicure", "100", true),
    ])
    func canSubmit(name: String, price: String, expected: Bool) {
        let viewModel = makeViewModel(.add(position: 0))
        viewModel.name = name
        viewModel.priceText = price

        #expect(viewModel.canSubmit == expected)
    }

    @Test func addWritesTrimmedServiceAtPosition() async {
        let repository = FakeServiceRepository()
        let viewModel = makeViewModel(.add(position: 3), repository: repository)
        viewModel.name = "  Manicure  "
        viewModel.priceText = "800"

        let saved = await viewModel.submit()

        #expect(saved)
        #expect(repository.services.count == 1)

        let service = repository.services.first
        #expect(service?.name == "Manicure")
        #expect(service?.price == 800)
        #expect(service?.isActive == true)
        #expect(service?.position == 3)
        #expect(viewModel.savedService?.id != nil)
        #expect(viewModel.savedService?.id == service?.id)
    }

    @Test func editLoadsFieldsAndKeepsOfferAndPosition() async {
        let existing = Service(
            id: "s1",
            name: "Old",
            price: 500,
            isActive: false,
            position: 2
        )
        let repository = FakeServiceRepository(services: [existing])
        let viewModel = makeViewModel(.edit(existing), repository: repository)

        #expect(viewModel.name == "Old")
        #expect(viewModel.priceText == "500")

        viewModel.name = "New"
        viewModel.priceText = "600"
        let saved = await viewModel.submit()

        #expect(saved)

        let service = repository.services.first
        #expect(service?.id == "s1")
        #expect(service?.name == "New")
        #expect(service?.price == 600)
        #expect(service?.isActive == false)
        #expect(service?.position == 2)
        #expect(viewModel.savedService == nil)
    }

    @Test func invalidSubmitWritesNothing() async {
        let repository = FakeServiceRepository()
        let viewModel = makeViewModel(.add(position: 0), repository: repository)
        viewModel.priceText = "100"

        let saved = await viewModel.submit()

        #expect(saved == false)
        #expect(repository.services.isEmpty)
        #expect(viewModel.errorMessage == nil)
    }

    @Test func failedWriteShowsErrorAndRetryClearsIt() async {
        let repository = FakeServiceRepository()
        repository.failsWrites = true
        let viewModel = makeViewModel(.add(position: 0), repository: repository)
        viewModel.name = "Manicure"
        viewModel.priceText = "800"

        let failed = await viewModel.submit()

        #expect(failed == false)
        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.isSaving == false)
        #expect(repository.services.isEmpty)

        repository.failsWrites = false
        let retried = await viewModel.submit()

        #expect(retried)
        #expect(viewModel.errorMessage == nil)
        #expect(repository.services.count == 1)
    }

    @Test func secondTapClearsTheEmoji() {
        let viewModel = makeViewModel(.add(position: 0))

        viewModel.selectEmoji("💅")
        #expect(viewModel.emoji == "💅")

        viewModel.selectEmoji("🎨")
        #expect(viewModel.emoji == "🎨")

        viewModel.selectEmoji("🎨")
        #expect(viewModel.emoji == nil)
    }

    @Test func addWritesTheEmoji() async {
        let repository = FakeServiceRepository()
        let viewModel = makeViewModel(.add(position: 0), repository: repository)
        viewModel.name = "Manicure"
        viewModel.priceText = "800"
        viewModel.selectEmoji("💅")

        _ = await viewModel.submit()

        #expect(repository.services.first?.emoji == "💅")
        #expect(viewModel.savedService?.emoji == "💅")
    }

    @Test func editLoadsTheEmojiAndCanClearIt() async {
        let existing = Service(
            id: "s1",
            name: "Manicure",
            price: 500,
            emoji: "💅"
        )
        let repository = FakeServiceRepository(services: [existing])
        let viewModel = makeViewModel(.edit(existing), repository: repository)
        #expect(viewModel.emoji == "💅")

        _ = await viewModel.submit()
        #expect(repository.services.first?.emoji == "💅")

        viewModel.selectEmoji("💅")
        _ = await viewModel.submit()
        #expect(repository.services.first?.emoji == nil)
    }

    @Test func tileShowsTheEmojiOrTheFirstLetter() {
        let viewModel = makeViewModel(.add(position: 0))
        #expect(viewModel.tileText == "")

        viewModel.name = "  manicure"
        #expect(viewModel.tileText == "M")

        viewModel.selectEmoji("💅")
        #expect(viewModel.tileText == "💅")
    }

    private func makeViewModel(
        _ mode: ServiceFormMode,
        repository: FakeServiceRepository = FakeServiceRepository()
    ) -> ServiceFormViewModel {
        ServiceFormViewModel(mode: mode, serviceRepository: repository)
    }
}
