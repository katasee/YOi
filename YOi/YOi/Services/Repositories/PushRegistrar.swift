protocol PushRegistrar {
    @MainActor func register() async throws -> String
    @MainActor func unregister()
}
