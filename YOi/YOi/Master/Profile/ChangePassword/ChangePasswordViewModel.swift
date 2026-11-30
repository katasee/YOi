import Foundation
import Observation

@MainActor
@Observable
final class ChangePasswordViewModel {
    var currentPassword = ""
    var newPassword = ""
    var repeatedPassword = ""

    private(set) var isSaving = false
    private(set) var isChanged = false
    private(set) var failure: PasswordFailure?

    private let accountRepository: AccountRepository

    init(accountRepository: AccountRepository = FirebaseAccountRepository()) {
        self.accountRepository = accountRepository
    }

    var canSubmit: Bool {
        currentPassword.isEmpty == false
            && newPassword.isEmpty == false
            && repeatedPassword.isEmpty == false
    }

    func submit() async {
        guard isSaving == false, canSubmit else { return }

        guard newPassword == repeatedPassword else {
            failure = .mismatch

            return
        }

        guard newPassword.count >= PasswordPolicy.minimumLength else {
            failure = .weak

            return
        }

        isSaving = true
        failure = nil
        defer { isSaving = false }

        do {
            try await accountRepository.reauthenticate(password: currentPassword)
            try await accountRepository.updatePassword(to: newPassword)
            isChanged = true
        } catch let error as AccountError {
            failure = PasswordFailure(error)
        } catch {
            failure = .generic
        }
    }
}
