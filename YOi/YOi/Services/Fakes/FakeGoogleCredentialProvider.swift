#if DEBUG
struct FakeGoogleCredentialProvider: GoogleCredentialProvider {
    let result: GoogleIDCredential?

    func credential() async throws -> GoogleIDCredential? {
        result
    }
}
#endif
