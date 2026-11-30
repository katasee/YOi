import Foundation
import Observation

@MainActor
@Observable
final class DeleteAccountViewModel {
    var password = ""

    private(set) var isDeleting = false
    private(set) var failure: PasswordFailure?

    private let accountRepository: AccountRepository
    private let userDataRepository: UserDataRepository

    init(
        accountRepository: AccountRepository = FirebaseAccountRepository(),
        userDataRepository: UserDataRepository = FirestoreUserDataRepository()
    ) {
        self.accountRepository = accountRepository
        self.userDataRepository = userDataRepository
    }

    var canSubmit: Bool {
        password.isEmpty == false
    }

    func delete() async -> Bool {
        guard isDeleting == false, canSubmit else { return false }

        isDeleting = true
        failure = nil
        defer { isDeleting = false }

        do {
            try await accountRepository.reauthenticate(password: password)
            try await userDataRepository.deleteAllData()
            try await accountRepository.deleteAccount()

            return true
        } catch let error as AccountError {
            failure = PasswordFailure(error)

            return false
        } catch {
            failure = .generic

            return false
        }
    }
}
