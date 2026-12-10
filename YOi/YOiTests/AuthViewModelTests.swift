import AuthenticationServices
import Testing
@testable import YOi

private let googleCredential = GoogleIDCredential(idToken: "id", accessToken: "access")

@MainActor
struct AuthViewModelTests {
    @Test func canSubmitNeedsNameOnSignUp() {
        let viewModel = makeViewModel()
        viewModel.email = "anya@example.com"
        viewModel.password = "secret-pass"
        viewModel.mode = .signUp

        #expect(viewModel.canSubmit == false)

        viewModel.name = "Аня"

        #expect(viewModel.canSubmit)
    }

    @Test func signInSucceeds() async {
        let viewModel = makeViewModel()
        viewModel.email = "anya@example.com"
        viewModel.password = "secret-pass"

        #expect(await viewModel.submit())
        #expect(viewModel.failure == nil)
        #expect(viewModel.pending == nil)
    }

    @Test func shortPasswordFailsBeforeSignUp() async {
        let viewModel = makeViewModel(FailingAuthRepository(error: .network))
        viewModel.mode = .signUp
        viewModel.email = "anya@example.com"
        viewModel.password = "123"
        viewModel.name = "Аня"

        #expect(await viewModel.submit() == false)
        #expect(viewModel.failure == .weakPassword)
    }

    @Test(arguments: [
        (AccountError.wrongPassword, AuthFailure.wrongCredentials),
        (.emailAlreadyInUse, .emailAlreadyInUse),
        (.accountExistsWithDifferentMethod, .useOtherMethod),
        (.network, .network),
    ])
    func accountErrorIsMapped(error: AccountError, failure: AuthFailure) async {
        let viewModel = makeViewModel(FailingAuthRepository(error: error))
        viewModel.email = "anya@example.com"
        viewModel.password = "secret-pass"

        _ = await viewModel.submit()

        #expect(viewModel.failure == failure)
    }

    @Test func typingClearsTheFailure() async {
        let viewModel = makeViewModel(FailingAuthRepository(error: .wrongPassword))
        viewModel.email = "anya@example.com"
        viewModel.password = "secret-pass"
        _ = await viewModel.submit()

        viewModel.email += "x"

        #expect(viewModel.failure == nil)
    }

    @Test func googleSignInSucceeds() async {
        let viewModel = makeViewModel()

        #expect(await viewModel.signInWithGoogle())
        #expect(viewModel.pending == nil)
    }

    @Test func cancelledGoogleShowsNoError() async {
        let viewModel = makeViewModel(google: nil)

        #expect(await viewModel.signInWithGoogle() == false)
        #expect(viewModel.failure == nil)
    }

    @Test func failedGoogleSignInIsMapped() async {
        let viewModel = makeViewModel(FailingAuthRepository(error: .accountExistsWithDifferentMethod))

        #expect(await viewModel.signInWithGoogle() == false)
        #expect(viewModel.failure == .useOtherMethod)
    }

    @Test func cancelledAppleShowsNoError() async {
        let viewModel = makeViewModel()

        viewModel.prepareAppleRequest(ASAuthorizationAppleIDProvider().createRequest())

        #expect(viewModel.pending == .apple)

        let signedIn = await viewModel.completeAppleSignIn(.failure(ASAuthorizationError(.canceled)))

        #expect(signedIn == false)
        #expect(viewModel.failure == nil)
        #expect(viewModel.pending == nil)
    }

    @Test func failedAppleShowsGeneric() async {
        let viewModel = makeViewModel()

        viewModel.prepareAppleRequest(ASAuthorizationAppleIDProvider().createRequest())
        _ = await viewModel.completeAppleSignIn(.failure(ASAuthorizationError(.failed)))

        #expect(viewModel.failure == .generic)
        #expect(viewModel.pending == nil)
    }

    private func makeViewModel(
        _ repository: AuthRepository? = nil,
        google: GoogleIDCredential? = googleCredential
    ) -> AuthViewModel {
        AuthViewModel(
            repository: repository ?? FakeAuthRepository(profile: profile),
            googleProvider: FakeGoogleCredentialProvider(result: google)
        )
    }

    private var profile: UserProfile {
        UserProfile(
            uid: "uid",
            name: "Аня",
            email: "anya@example.com"
        )
    }
}
