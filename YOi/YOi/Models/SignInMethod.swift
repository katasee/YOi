enum SignInMethod {
    case password
    case apple
    case google

    private static let priority: [SignInMethod] = [.password, .apple, .google]

    static func preferred(among methods: [SignInMethod]) -> SignInMethod {
        priority.first(where: methods.contains) ?? .password
    }
}
