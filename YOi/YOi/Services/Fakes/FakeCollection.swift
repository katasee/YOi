import Foundation
import Synchronization

#if DEBUG
struct FakeWriteError: Error {
    static func throwIf(_ failsWrites: Bool) throws {
        if failsWrites {
            throw FakeWriteError()
        }
    }
}

struct FakeListenerError: Error {}

final class FakeCollection<Element> {
    private struct State {
        var elements: [Element]
        var observers: [UUID: (Result<[Element], any Error>) -> Void] = [:]
        var failsWrites = false
        var holdsSnapshots = false
    }

    private let state: Mutex<State>

    init(_ elements: [Element]) {
        state = Mutex(State(elements: elements))
    }

    var elements: [Element] {
        state.withLock { $0.elements }
    }

    var failsWrites: Bool {
        get { state.withLock { $0.failsWrites } }
        set { state.withLock { $0.failsWrites = newValue } }
    }

    var holdsSnapshots: Bool {
        get { state.withLock { $0.holdsSnapshots } }
        set { state.withLock { $0.holdsSnapshots = newValue } }
    }

    func observe<Value>(_ read: @escaping ([Element]) -> Value) -> AsyncThrowingStream<Value, Error> {
        let key = UUID()
        let (stream, continuation) = AsyncThrowingStream.makeStream(
            of: Value.self,
            bufferingPolicy: .bufferingNewest(1)
        )

        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { $0.observers[key] = nil }
        }

        state.withLock { state in
            state.observers[key] = { result in
                switch result {
                case .success(let elements): continuation.yield(read(elements))
                case .failure(let error): continuation.finish(throwing: error)
                }
            }

            if state.holdsSnapshots == false {
                continuation.yield(read(state.elements))
            }
        }

        return stream
    }

    func write(_ apply: (inout [Element]) -> Void) throws {
        try FakeWriteError.throwIf(failsWrites)

        state.withLock { state in
            apply(&state.elements)

            for observer in state.observers.values {
                observer(.success(state.elements))
            }
        }
    }

    func failListeners() {
        let observers = state.withLock { Array($0.observers.values) }

        for observer in observers {
            observer(.failure(FakeListenerError()))
        }
    }
}
#endif
