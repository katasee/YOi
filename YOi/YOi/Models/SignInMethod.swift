enum SignInMethod: CaseIterable {
    case password
    case apple
    case google

    static func preferred(among methods: [SignInMethod]) -> SignInMethod {
        allCases.first(where: methods.contains) ?? .password
    }
}
