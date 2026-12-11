import Testing
@testable import YOi

@MainActor
struct VerifyEmailViewModelTests {
    @Test func verifiedEmailPasses() async {
        let viewModel = makeViewModel(fakeRepository(isEmailVerified: true))

        #expect(await viewModel.check(reportsPending: true))
        #expect(viewModel.message == nil)
    }

    @Test(arguments: [true, false])
    func unverifiedReportsOnlyWhenAsked(reportsPending: Bool) async {
        let viewModel = makeViewModel(fakeRepository(isEmailVerified: false))

        #expect(await viewModel.check(reportsPending: reportsPending) == false)
        #expect(viewModel.message == (reportsPending ? .notVerified : nil))
    }

    @Test func failedReloadReportsGeneric() async {
        let viewModel = makeViewModel(FailingAuthRepository())

        #expect(await viewModel.check(reportsPending: true) == false)
        #expect(viewModel.message == .generic)
    }

    @Test func resendStartsTheCooldown() async {
        let viewModel = makeViewModel(fakeRepository(isEmailVerified: false))

        await viewModel.resend()

        #expect(viewModel.message == .sent)
        #expect(viewModel.resendSecondsLeft == VerifyEmailViewModel.resendCooldown)
        #expect(viewModel.cooldownRun == 1)
        #expect(viewModel.canResend == false)

        await viewModel.resend()

        #expect(viewModel.cooldownRun == 1)
    }

    @Test func tooManyRequestsStillCoolsDown() async {
        let viewModel = makeViewModel(FailingAuthRepository(error: .tooManyRequests))

        await viewModel.resend()

        #expect(viewModel.message == .tooManyRequests)
        #expect(viewModel.resendSecondsLeft == VerifyEmailViewModel.resendCooldown)
    }

    @Test func failedResendAllowsRetry() async {
        let viewModel = makeViewModel(FailingAuthRepository())

        await viewModel.resend()

        #expect(viewModel.message == .generic)
        #expect(viewModel.resendSecondsLeft == 0)
        #expect(viewModel.canResend)
    }

    private func makeViewModel(_ repository: AuthRepository) -> VerifyEmailViewModel {
        VerifyEmailViewModel(email: "anya@example.com", authRepository: repository)
    }

    private func fakeRepository(isEmailVerified: Bool) -> FakeAuthRepository {
        FakeAuthRepository(
            profile: UserProfile(
                uid: "uid",
                name: "Аня",
                email: "anya@example.com"
            ),
            isEmailVerified: isEmailVerified
        )
    }
}
