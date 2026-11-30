import FirebaseAuth

final class FirebaseAccountRepository: AccountRepository {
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

    private func currentUser() throws -> User {
        guard let user = Auth.auth().currentUser else { throw AccountError.requiresRecentLogin }

        return user
    }
}
