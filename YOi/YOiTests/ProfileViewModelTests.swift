import Foundation
import Testing
@testable import YOi

@MainActor
struct ProfileViewModelTests {
    @Test func linkFollowsTheStoredPage() async {
        let repository = FakeBookingPageRepository(page: openPage)
        let viewModel = viewModel(repository)
        let observation = Task { await viewModel.observeBookingPage() }
        defer { observation.cancel() }

        await eventually { viewModel.bookingLink == URL(string: "https://getyoi.app/book/anna") }

        var closed = openPage
        closed.isEnabled = false
        repository.push(closed)

        await eventually { viewModel.bookingLink == nil }
    }

    @Test func failedListenerKeepsTheLink() async {
        let repository = FakeBookingPageRepository(page: openPage)
        let viewModel = viewModel(repository)
        let observation = Task { await viewModel.observeBookingPage() }
        await eventually { viewModel.bookingLink != nil }

        repository.failListeners()
        await observation.value

        #expect(viewModel.bookingLink == URL(string: "https://getyoi.app/book/anna"))
    }

    private var openPage: BookingPage {
        BookingPage(isEnabled: true, slug: "anna", displayName: "Anna")
    }

    private func viewModel(_ repository: FakeBookingPageRepository) -> ProfileViewModel {
        ProfileViewModel(
            accountRepository: FakeAccountRepository(password: "p"),
            bookingPageRepository: repository
        )
    }
}
