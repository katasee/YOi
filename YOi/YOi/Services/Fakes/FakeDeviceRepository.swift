import Synchronization

#if DEBUG
final class FakeDeviceRepository: DeviceRepository {
    private struct State {
        var tokens: Set<String> = []
        var saveCount = 0
        var removeCount = 0
        var error: DeviceError?
        var saveDelay: Duration?
        var removeDelay: Duration?
    }

    private let state = Mutex(State())

    var tokens: Set<String> {
        state.withLock { $0.tokens }
    }

    var saveCount: Int {
        state.withLock { $0.saveCount }
    }

    var removeCount: Int {
        state.withLock { $0.removeCount }
    }

    var error: DeviceError? {
        get { state.withLock { $0.error } }
        set { state.withLock { $0.error = newValue } }
    }

    var saveDelay: Duration? {
        get { state.withLock { $0.saveDelay } }
        set { state.withLock { $0.saveDelay = newValue } }
    }

    var removeDelay: Duration? {
        get { state.withLock { $0.removeDelay } }
        set { state.withLock { $0.removeDelay = newValue } }
    }

    func save(token: String) async throws {
        let (error, delay) = state.withLock { state in
            state.saveCount += 1

            if state.error == nil {
                state.tokens.insert(token)
            }

            return (state.error, state.saveDelay)
        }

        try await finish(error, after: delay)
    }

    func remove(token: String) async throws {
        let (error, delay) = state.withLock { state in
            state.removeCount += 1

            if state.error == nil {
                state.tokens.remove(token)
            }

            return (state.error, state.removeDelay)
        }

        try await finish(error, after: delay)
    }

    private func finish(_ error: DeviceError?, after delay: Duration?) async throws {
        if let delay {
            try? await Task.sleep(for: delay)
        }

        if let error {
            throw error
        }
    }
}
#endif
