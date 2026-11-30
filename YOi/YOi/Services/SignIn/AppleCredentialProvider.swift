protocol AppleCredentialProvider {
    @MainActor func credential() async throws -> AppleIDCredential?
}
