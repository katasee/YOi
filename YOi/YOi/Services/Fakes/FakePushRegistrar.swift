#if DEBUG
@MainActor
final class FakePushRegistrar: PushRegistrar {
    let token: String
    var error: DeviceError?
    private(set) var registerCount = 0
    private(set) var unregisterCount = 0

    nonisolated init(token: String = "0aff") {
        self.token = token
    }

    func register() async throws -> String {
        registerCount += 1

        if let error {
            throw error
        }

        return token
    }

    func unregister() {
        unregisterCount += 1
    }
}
#endif
