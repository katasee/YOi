struct ProfileViewModel {
    let showsChangePassword: Bool

    init(accountRepository: AccountRepository = FirebaseAccountRepository()) {
        showsChangePassword = accountRepository.signInMethod == .password
    }
}
