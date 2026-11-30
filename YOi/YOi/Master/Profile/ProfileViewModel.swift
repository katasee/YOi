import Observation

@MainActor
@Observable
final class ProfileViewModel {
    let showsChangePassword: Bool

    init(accountRepository: AccountRepository = FirebaseAccountRepository()) {
        showsChangePassword = accountRepository.signInMethod == .password
    }
}
