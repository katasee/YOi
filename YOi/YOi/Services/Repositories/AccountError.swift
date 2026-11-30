enum AccountError: Error {
    case profileNotFound
    case wrongPassword
    case weakPassword
    case requiresRecentLogin
    case accountMismatch
    case invalidEmail
    case emailAlreadyInUse
    case accountExistsWithDifferentMethod
    case tooManyRequests
    case network
    case generic
}
