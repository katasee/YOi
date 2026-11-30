import FirebaseAuth
import FirebaseFirestore

final class FirebaseAuthRepository: AuthRepository {
    private var db: Firestore { Firestore.firestore() }

    var currentUserId: String? { Auth.auth().currentUser?.uid }

    var currentEmail: String? { Auth.auth().currentUser?.email }

    var currentDisplayName: String? { Auth.auth().currentUser?.displayName }

    var isEmailVerified: Bool { Auth.auth().currentUser?.isEmailVerified ?? false }

    func signUp(
        email: String,
        password: String,
        name: String
    ) async throws {
        let result: AuthDataResult

        do {
            result = try await Auth.auth().createUser(withEmail: email, password: password)
        } catch {
            throw AccountError(firebase: error)
        }

        try await writeProfile(
            uid: result.user.uid,
            name: name,
            email: email
        )

        Auth.auth().useAppLanguage()
        try? await result.user.sendEmailVerification()
    }

    func signIn(email: String, password: String) async throws {
        do {
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func signInWithApple(_ credential: AppleIDCredential) async throws {
        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: credential.idToken,
            rawNonce: credential.rawNonce,
            fullName: credential.fullName
        )
        let result: AuthDataResult

        do {
            result = try await Auth.auth().signIn(with: firebaseCredential)
        } catch {
            throw AccountError(providerSignIn: error)
        }

        guard let name = credential.fullName?.formatted(), name.isEmpty == false,
              result.user.displayName == nil else { return }

        let change = result.user.createProfileChangeRequest()
        change.displayName = name
        try? await change.commitChanges()
    }

    func signInWithGoogle(_ credential: GoogleIDCredential) async throws {
        let firebaseCredential = GoogleAuthProvider.credential(
            withIDToken: credential.idToken,
            accessToken: credential.accessToken
        )

        do {
            _ = try await Auth.auth().signIn(with: firebaseCredential)
        } catch {
            throw AccountError(providerSignIn: error)
        }
    }

    func signOut() async throws {
        try Auth.auth().signOut()

        let db = Firestore.firestore()
        try? await db.terminate()
        try? await db.clearPersistence()
    }

    func fetchProfile() async throws -> UserProfile {
        guard let uid = currentUserId else { throw AccountError.profileNotFound }

        let snapshot = try await db.collection("users").document(uid).getDocument()

        guard snapshot.exists else { throw AccountError.profileNotFound }

        return try snapshot.data(as: UserProfile.self)
    }

    func createProfile(name: String) async throws {
        guard let user = Auth.auth().currentUser else { throw AccountError.profileNotFound }

        try await writeProfile(
            uid: user.uid,
            name: name,
            email: user.email ?? ""
        )
    }

    func reloadUser() async throws {
        let user = try currentUser()

        do {
            try await user.reload()
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func refreshIdToken() async throws {
        let user = try currentUser()

        do {
            _ = try await user.getIDTokenResult(forcingRefresh: true)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func sendEmailVerification() async throws {
        let user = try currentUser()
        Auth.auth().useAppLanguage()

        do {
            try await user.sendEmailVerification()
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func sendPasswordReset(email: String) async throws {
        Auth.auth().useAppLanguage()

        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch let error as NSError where error.domain == AuthErrors.domain
            && error.code == AuthErrorCode.userNotFound.rawValue {
        } catch {
            throw AccountError(firebase: error)
        }
    }

    private func currentUser() throws -> User {
        guard let user = Auth.auth().currentUser else { throw AccountError.requiresRecentLogin }

        return user
    }

    private func writeProfile(
        uid: String,
        name: String,
        email: String
    ) async throws {
        let profile = UserProfile(
            uid: uid,
            name: name,
            email: email,
            onboardingStep: OnboardingStep.welcome.rawValue,
            currency: Currency.regional(Locale.current.region).rawValue
        )
        let encoded = try Firestore.Encoder().encode(profile)
        try await db.collection("users")
            .document(uid)
            .setData(encoded)
    }
}
