import Synchronization

#if DEBUG
final class FakeConnectionMonitor: ConnectionMonitor {
    private struct State {
        var isConnected: Bool
        var listener: AsyncStream<Bool>.Continuation?
    }

    private let state: Mutex<State>

    init(isConnected: Bool = true) {
        state = Mutex(State(isConnected: isConnected))
    }

    func observeConnection() -> AsyncStream<Bool> {
        let (stream, continuation) = AsyncStream.makeStream(of: Bool.self)

        state.withLock { state in
            state.listener = continuation
            continuation.yield(state.isConnected)
        }

        return stream
    }

    func change(isConnected: Bool) {
        state.withLock { state in
            state.isConnected = isConnected
            state.listener?.yield(isConnected)
        }
    }
}
#endif
