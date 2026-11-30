#if DEBUG
final class FailingAccountRepository: AccountRepository {
    private let error: AccountError

    init(error: AccountError = .generic) {
        self.error = error
    }

    func reauthenticate(password: String) async throws {
        throw error
    }

    func updatePassword(to newPassword: String) async throws {
        throw error
    }

    func deleteAccount() async throws {
        throw error
    }
}
#endif
