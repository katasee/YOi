import Synchronization

final class RefusalFeed: Sendable {
    private let listener = Mutex<AsyncStream<RefusedChange>.Continuation?>(nil)

    func stream() -> AsyncStream<RefusedChange> {
        let (stream, continuation) = AsyncStream.makeStream(of: RefusedChange.self)
        listener.withLock { $0 = continuation }

        return stream
    }

    func send(_ change: RefusedChange) {
        listener.withLock { _ = $0?.yield(change) }
    }
}
