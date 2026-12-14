import Testing
@testable import YOi

private func appleCredential(code: String?) -> AppleIDCredential {
    AppleIDCredential(
        idToken: "id",
        rawNonce: "nonce",
        fullName: nil,
        authorizationCode: code
    )
}

private func googleCredential() -> GoogleIDCredential {
    GoogleIDCredential(idToken: "id", accessToken: "access")
}

@MainActor
struct DeleteAccountViewModelTests {
    @Test func passwordAccountNeedsPassword() {
        let password = makeViewModel(FakeAccountRepository(password: "p"))
        let apple = makeViewModel(FakeAccountRepository(password: "p", signInMethod: .apple))

        #expect(password.canSubmit == false)
        #expect(apple.canSubmit)
    }

    @Test func rightPasswordDeletesAll() async {
        let account = FakeAccountRepository(password: "p")
        let data = FakeUserDataRepository()
        let viewModel = makeViewModel(account, data: data)
        viewModel.password = "p"

        #expect(await viewModel.delete())
        #expect(data.isDeleted)
        #expect(account.isDeleted)
    }

    @Test func wrongPasswordDeletesNothing() async {
        let account = FakeAccountRepository(password: "p")
        let data = FakeUserDataRepository()
        let viewModel = makeViewModel(account, data: data)
        viewModel.password = "x"

        #expect(await viewModel.delete() == false)
        #expect(viewModel.failure == .wrongPassword)
        #expect(data.isDeleted == false)
        #expect(account.isDeleted == false)
    }

    @Test(arguments: [SignInMethod.apple, .google])
    func cancelledPromptDeletesNothing(method: SignInMethod) async {
        let account = FakeAccountRepository(password: "p", signInMethod: method)
        let data = FakeUserDataRepository()
        let viewModel = makeViewModel(
            account,
            data: data,
            apple: nil,
            google: nil
        )

        #expect(await viewModel.delete() == false)
        #expect(viewModel.failure == nil)
        #expect(data.isDeleted == false)
        #expect(account.isDeleted == false)
    }

    @Test func appleWithoutCodeDeletesNothing() async {
        let account = FakeAccountRepository(password: "p", signInMethod: .apple)
        let data = FakeUserDataRepository()
        let viewModel = makeViewModel(
            account,
            data: data,
            apple: appleCredential(code: nil)
        )

        #expect(await viewModel.delete() == false)
        #expect(viewModel.failure == .generic)
        #expect(data.isDeleted == false)
        #expect(account.isDeleted == false)
    }

    @Test func appleWithCodeDeletesAll() async {
        let account = FakeAccountRepository(password: "p", signInMethod: .apple)
        let data = FakeUserDataRepository()
        let viewModel = makeViewModel(account, data: data)

        #expect(await viewModel.delete())
        #expect(data.isDeleted)
        #expect(account.isDeleted)
    }

    @Test func failedDataWipeKeepsTheAccount() async {
        let account = FakeAccountRepository(password: "p")
        let viewModel = makeViewModel(account, data: FakeUserDataRepository(error: FakeWriteError()))
        viewModel.password = "p"

        #expect(await viewModel.delete() == false)
        #expect(viewModel.failure == .generic)
        #expect(account.isDeleted == false)
    }

    @Test func googleReauthDisconnectsCalendar() async {
        let account = FakeAccountRepository(password: "p", signInMethod: .google)
        let calendar = FakeGoogleCalendarRepository(session: "kate@gmail.com")
        let viewModel = makeViewModel(account, googleCalendar: calendar)

        #expect(await viewModel.delete())
        #expect(calendar.disconnectCount == 1)
    }

    @Test func passwordDeletionLeavesCalendarToSignOut() async {
        let calendar = FakeGoogleCalendarRepository(session: "kate@gmail.com")
        let viewModel = makeViewModel(FakeAccountRepository(password: "p"), googleCalendar: calendar)
        viewModel.password = "p"

        #expect(await viewModel.delete())
        #expect(calendar.disconnectCount == 0)
    }

    private func makeViewModel(
        _ account: AccountRepository,
        data: FakeUserDataRepository? = nil,
        apple: AppleIDCredential? = appleCredential(code: "c"),
        google: GoogleIDCredential? = googleCredential(),
        googleCalendar: FakeGoogleCalendarRepository = FakeGoogleCalendarRepository()
    ) -> DeleteAccountViewModel {
        DeleteAccountViewModel(
            accountRepository: account,
            userDataRepository: data ?? FakeUserDataRepository(),
            appleProvider: FakeAppleCredentialProvider(result: apple),
            googleProvider: FakeGoogleCredentialProvider(result: google),
            googleCalendar: googleCalendar
        )
    }
}
