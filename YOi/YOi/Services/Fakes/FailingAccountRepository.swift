#if DEBUG
final class FailingAccountRepository: AccountRepository {
    private let error: AccountError

    init(error: AccountError = .generic) {
        self.error = error
    }

    var signInMethod: SignInMethod { .password }

    func reauthenticate(password: String) async throws {
        throw error
    }

    func reauthenticateWithApple(_ credential: AppleIDCredential) async throws {
        throw error
    }

    func reauthenticateWithGoogle(_ credential: GoogleIDCredential) async throws {
        throw error
    }

    func revokeAppleToken(authorizationCode: String) async throws {
        throw error
    }

    func updatePassword(to newPassword: String) async throws {
        throw error
    }

    func deleteAccount() async throws {
        throw error
    }

    func idToken() async throws -> String {
        throw error
    }
}
#endif
