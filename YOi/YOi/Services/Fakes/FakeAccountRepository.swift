#if DEBUG
final class FakeAccountRepository: AccountRepository {
    private var password: String

    init(password: String) {
        self.password = password
    }

    func reauthenticate(password: String) async throws {
        guard password == self.password else { throw AccountError.wrongPassword }
    }

    func updatePassword(to newPassword: String) async throws {
        password = newPassword
    }

    func deleteAccount() async throws {}
}
#endif
