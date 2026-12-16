import Foundation
import Observation

@MainActor
@Observable
final class DeleteAccountViewModel {
    var password = ""

    let signInMethod: SignInMethod

    private(set) var isDeleting = false
    private(set) var failure: AccountFailure?

    private let accountRepository: AccountRepository
    private let userDataRepository: UserDataRepository
    private let appleProvider: AppleCredentialProvider
    private let googleProvider: GoogleCredentialProvider
    private let googleCalendar: GoogleCalendarRepository

    init(
        accountRepository: AccountRepository = FirebaseAccountRepository(),
        userDataRepository: UserDataRepository = FirestoreUserDataRepository(),
        appleProvider: AppleCredentialProvider,
        googleProvider: GoogleCredentialProvider = GoogleSignInRequest(),
        googleCalendar: GoogleCalendarRepository = GoogleCalendarAPIRepository()
    ) {
        self.accountRepository = accountRepository
        self.userDataRepository = userDataRepository
        self.appleProvider = appleProvider
        self.googleProvider = googleProvider
        self.googleCalendar = googleCalendar
        signInMethod = accountRepository.signInMethod
    }

    var canSubmit: Bool {
        signInMethod != .password || password.isEmpty == false
    }

    func delete() async -> Bool {
        guard isDeleting == false, canSubmit else { return false }

        isDeleting = true
        failure = nil
        defer { isDeleting = false }

        do {
            guard try await confirmIdentity() else { return false }

            try await userDataRepository.deleteAllData()
            try await accountRepository.deleteAccount()

            return true
        } catch let error as AccountError {
            failure = AccountFailure(error)

            return false
        } catch {
            failure = .generic

            return false
        }
    }

    private func confirmIdentity() async throws -> Bool {
        switch signInMethod {
        case .password:
            try await accountRepository.reauthenticate(password: password)
        case .apple:
            guard let credential = try await appleProvider.credential() else { return false }
            guard let code = credential.authorizationCode else { throw AccountError.generic }

            try await accountRepository.reauthenticateWithApple(credential)
            try await accountRepository.revokeAppleToken(authorizationCode: code)
        case .google:
            await googleCalendar.disconnect()

            guard let credential = try await googleProvider.credential() else { return false }

            try await accountRepository.reauthenticateWithGoogle(credential)
        }

        return true
    }
}
