import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    let showsChangePassword: Bool

    private(set) var bookingLink: URL?

    private let bookingPageRepository: BookingPageRepository

    init(
        accountRepository: AccountRepository = FirebaseAccountRepository(),
        bookingPageRepository: BookingPageRepository
    ) {
        showsChangePassword = accountRepository.signInMethod == .password
        self.bookingPageRepository = bookingPageRepository
    }

    func observeBookingPage() async {
        do {
            for try await page in bookingPageRepository.observePage() {
                bookingLink = page?.publicLink
            }
        } catch {
            return
        }
    }
}
