import Testing
@testable import YOi

@MainActor
struct ChangePasswordViewModelTests {
    @Test func canSubmitNeedsAllFields() {
        let viewModel = makeViewModel(FakeAccountRepository(password: "old-pass"), repeated: "")

        #expect(viewModel.canSubmit == false)

        viewModel.repeatedPassword = "new-password"

        #expect(viewModel.canSubmit)
    }

    @Test func mismatchFailsBeforeTheNetwork() async {
        let viewModel = makeViewModel(
            FailingAccountRepository(),
            new: "new-password",
            repeated: "other-password"
        )

        await viewModel.submit()

        #expect(viewModel.failure == .mismatch)
    }

    @Test func shortPasswordFailsBeforeTheNetwork() async {
        let viewModel = makeViewModel(
            FailingAccountRepository(),
            new: "abc",
            repeated: "abc"
        )

        await viewModel.submit()

        #expect(viewModel.failure == .weak)
    }

    @Test func wrongCurrentPasswordIsReported() async {
        let viewModel = makeViewModel(FakeAccountRepository(password: "old-pass"), current: "wrong-pass")

        await viewModel.submit()

        #expect(viewModel.failure == .wrongPassword)
        #expect(viewModel.isChanged == false)
    }

    @Test func changeSucceeds() async throws {
        let repository = FakeAccountRepository(password: "old-pass")
        let viewModel = makeViewModel(repository)

        await viewModel.submit()

        #expect(viewModel.isChanged)
        #expect(viewModel.failure == nil)
        try await repository.reauthenticate(password: "new-password")
    }

    private func makeViewModel(
        _ repository: AccountRepository,
        current: String = "old-pass",
        new: String = "new-password",
        repeated: String = "new-password"
    ) -> ChangePasswordViewModel {
        let viewModel = ChangePasswordViewModel(accountRepository: repository)
        viewModel.currentPassword = current
        viewModel.newPassword = new
        viewModel.repeatedPassword = repeated

        return viewModel
    }
}
