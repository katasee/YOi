import FirebaseAuth

final class FirebaseAccountRepository: AccountRepository {
    var signInMethod: SignInMethod {
        let providerIDs = Auth.auth().currentUser?.providerData.map(\.providerID) ?? []
        return .preferred(among: providerIDs.compactMap(Self.signInMethod))
    }

    func reauthenticate(password: String) async throws {
        let user = try currentUser()

        guard let email = user.email else { throw AccountError.generic }

        let credential = EmailAuthProvider.credential(withEmail: email, password: password)

        do {
            _ = try await user.reauthenticate(with: credential)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func reauthenticateWithApple(_ credential: AppleIDCredential) async throws {
        try await reauthenticate(with: .apple(credential))
    }

    func reauthenticateWithGoogle(_ credential: GoogleIDCredential) async throws {
        try await reauthenticate(with: .google(credential))
    }

    func revokeAppleToken(authorizationCode: String) async throws {
        do {
            try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func updatePassword(to newPassword: String) async throws {
        let user = try currentUser()

        do {
            try await user.updatePassword(to: newPassword)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func deleteAccount() async throws {
        let user = try currentUser()

        do {
            try await user.delete()
        } catch {
            throw AccountError(firebase: error)
        }
    }

    func idToken() async throws -> String {
        let user = try currentUser()

        do {
            return try await user.getIDToken(forcingRefresh: true)
        } catch {
            throw AccountError(firebase: error)
        }
    }

    private func reauthenticate(with credential: AuthCredential) async throws {
        let user = try currentUser()

        do {
            _ = try await user.reauthenticate(with: credential)
        } catch {
            throw AccountError(providerReauthentication: error)
        }
    }

    private func currentUser() throws -> User {
        guard let user = Auth.auth().currentUser else { throw AccountError.requiresRecentLogin }

        return user
    }

    private static func signInMethod(providerID: String) -> SignInMethod? {
        switch providerID {
        case EmailAuthProviderID: .password
        case "apple.com": .apple
        case GoogleAuthProviderID: .google
        default: nil
        }
    }
}
