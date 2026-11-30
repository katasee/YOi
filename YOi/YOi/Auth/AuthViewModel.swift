import AuthenticationServices
import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    enum Mode {
        case signIn
        case signUp
    }

    enum PendingMethod {
        case email
        case apple
        case google
    }

    var mode: Mode = .signIn
    var email = "" {
        didSet { failure = nil }
    }
    var password = "" {
        didSet { failure = nil }
    }
    var name = "" {
        didSet { failure = nil }
    }
    private(set) var failure: AuthFailure?
    private(set) var pending: PendingMethod?

    private let repository: AuthRepository
    private let googleProvider: GoogleCredentialProvider
    private var appleNonce = AppleRequestNonce()

    init(
        repository: AuthRepository = FirebaseAuthRepository(),
        googleProvider: GoogleCredentialProvider = GoogleSignInRequest()
    ) {
        self.repository = repository
        self.googleProvider = googleProvider
    }

    private var hasCredentials: Bool {
        !email.isEmpty && !password.isEmpty
    }

    var canSubmit: Bool {
        guard pending == nil else { return false }

        return switch mode {
        case .signIn: hasCredentials
        case .signUp: hasCredentials && !name.isEmpty
        }
    }

    func submit() async -> Bool {
        if mode == .signUp, password.count < PasswordPolicy.minimumLength {
            failure = .weakPassword
            return false
        }

        pending = .email
        failure = nil
        defer { pending = nil }

        do {
            switch mode {
            case .signIn:
                try await repository.signIn(email: email, password: password)
            case .signUp:
                try await repository.signUp(
                    email: email,
                    password: password,
                    name: name
                )
            }
            return true
        } catch let error as AccountError {
            failure = AuthFailure(error)
            return false
        } catch {
            failure = .generic
            return false
        }
    }

    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        failure = nil
        pending = .apple
        appleNonce.configure(request)
    }

    func completeAppleSignIn(_ result: Result<ASAuthorization, Error>) async -> Bool {
        defer { pending = nil }

        switch result {
        case .success(let authorization):
            guard let credential = appleNonce.credential(from: authorization) else {
                failure = .generic
                return false
            }

            return await performSignIn {
                try await repository.signInWithApple(credential)
                return true
            }
        case .failure(let error as ASAuthorizationError) where error.code == .canceled:
            return false
        case .failure:
            failure = .generic
            return false
        }
    }

    func signInWithGoogle() async -> Bool {
        guard pending == nil else { return false }

        failure = nil
        pending = .google
        defer { pending = nil }

        return await performSignIn {
            guard let credential = try await googleProvider.credential() else { return false }

            try await repository.signInWithGoogle(credential)
            return true
        }
    }

    private func performSignIn(_ signIn: () async throws -> Bool) async -> Bool {
        do {
            return try await signIn()
        } catch let error as AccountError {
            failure = AuthFailure(error)
            return false
        } catch {
            failure = .generic
            return false
        }
    }
}
