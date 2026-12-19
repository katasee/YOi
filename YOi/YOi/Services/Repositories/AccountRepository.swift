protocol AccountRepository {
    var signInMethod: SignInMethod { get }
    func reauthenticate(password: String) async throws
    func updatePassword(to newPassword: String) async throws
    func reauthenticateWithApple(_ credential: AppleIDCredential) async throws
    func reauthenticateWithGoogle(_ credential: GoogleIDCredential) async throws
    func revokeAppleToken(authorizationCode: String) async throws
    func deleteAccount() async throws
    func idToken() async throws -> String
}
