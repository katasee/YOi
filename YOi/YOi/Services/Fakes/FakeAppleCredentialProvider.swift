#if DEBUG
struct FakeAppleCredentialProvider: AppleCredentialProvider {
    let result: AppleIDCredential?

    func credential() async throws -> AppleIDCredential? {
        result
    }
}
#endif
