import Foundation

#if DEBUG
final class FakeAuthRepository: AuthRepository {
    private let profile: UserProfile
    private var isSignedOut = false

    let isEmailVerified: Bool

    init(profile: UserProfile, isEmailVerified: Bool = true) {
        self.profile = profile
        self.isEmailVerified = isEmailVerified
    }

    var currentUserId: String? { isSignedOut ? nil : profile.uid }

    var currentEmail: String? { profile.email }

    var currentDisplayName: String? { profile.name }

    func signUp(
        email: String,
        password: String,
        name: String
    ) async throws {}

    func signIn(email: String, password: String) async throws {}

    func signInWithApple(_ credential: AppleIDCredential) async throws {}

    func signInWithGoogle(_ credential: GoogleIDCredential) async throws {}

    func signOut() async throws {
        isSignedOut = true
    }

    func fetchProfile() async throws -> UserProfile {
        profile
    }

    func createProfile(name: String) async throws {}

    func reloadUser() async throws {}

    func refreshIdToken() async throws {}

    func sendEmailVerification() async throws {}

    func sendPasswordReset(email: String) async throws {}
}
#endif
