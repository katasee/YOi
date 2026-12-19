#if DEBUG
final class FakeAccountRepository: AccountRepository {
    private var password: String

    let signInMethod: SignInMethod

    private(set) var isDeleted = false

    init(password: String, signInMethod: SignInMethod = .password) {
        self.password = password
        self.signInMethod = signInMethod
    }

    func reauthenticate(password: String) async throws {
        guard password == self.password else { throw AccountError.wrongPassword }
    }

    func reauthenticateWithApple(_ credential: AppleIDCredential) async throws {}

    func reauthenticateWithGoogle(_ credential: GoogleIDCredential) async throws {}

    func revokeAppleToken(authorizationCode: String) async throws {}

    func updatePassword(to newPassword: String) async throws {
        password = newPassword
    }

    func deleteAccount() async throws {
        isDeleted = true
    }

    func idToken() async throws -> String {
        "token"
    }
}
#endif
