protocol GoogleCredentialProvider {
    @MainActor func credential() async throws -> GoogleIDCredential?
}
