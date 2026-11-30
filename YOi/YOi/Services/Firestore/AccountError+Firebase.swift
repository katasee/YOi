import FirebaseAuth

extension AccountError {
    init(firebase error: Error) {
        let error = error as NSError

        guard error.domain == AuthErrors.domain,
              let code = AuthErrorCode(rawValue: error.code) else {
            self = .generic
            return
        }

        self = switch code {
        case .wrongPassword, .invalidCredential, .userMismatch: .wrongPassword
        case .weakPassword, .passwordDoesNotMeetRequirements: .weakPassword
        case .requiresRecentLogin: .requiresRecentLogin
        case .invalidEmail: .invalidEmail
        case .emailAlreadyInUse: .emailAlreadyInUse
        case .accountExistsWithDifferentCredential: .accountExistsWithDifferentMethod
        case .tooManyRequests: .tooManyRequests
        case .networkError: .network
        default: .generic
        }
    }

    init(providerSignIn error: Error) {
        let accountError = AccountError(firebase: error)
        self = accountError == .wrongPassword ? .generic : accountError
    }

    init(providerReauthentication error: Error) {
        let error = error as NSError
        let isMismatch = error.domain == AuthErrors.domain
            && error.code == AuthErrorCode.userMismatch.rawValue
        self = isMismatch ? .accountMismatch : AccountError(providerSignIn: error)
    }
}
