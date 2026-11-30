enum AccountError: Error {
    case profileNotFound
    case wrongPassword
    case weakPassword
    case requiresRecentLogin
    case invalidEmail
    case emailAlreadyInUse
    case accountExistsWithDifferentMethod
    case tooManyRequests
    case network
    case generic
}
