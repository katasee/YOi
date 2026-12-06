import Foundation
import Synchronization

#if DEBUG
final class FakeEventRepository: EventRepository {
    private struct State {
        var events: [PlanEvent]
        var observers: [UUID: (Result<[PlanEvent], any Error>) -> Void] = [:]
        var failsWrites = false
    }

    private let state: Mutex<State>

    init(events: [PlanEvent] = []) {
        state = Mutex(State(events: events))
    }

    var events: [PlanEvent] {
        state.withLock { $0.events }
    }

    var failsWrites: Bool {
        get { state.withLock { $0.failsWrites } }
        set { state.withLock { $0.failsWrites = newValue } }
    }

    func observeEvents() -> AsyncThrowingStream<[PlanEvent], Error> {
        let key = UUID()
        let (stream, continuation) = AsyncThrowingStream.makeStream(
            of: [PlanEvent].self,
            bufferingPolicy: .bufferingNewest(1)
        )

        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { $0.observers[key] = nil }
        }

        state.withLock { state in
            state.observers[key] = { result in
                switch result {
                case .success(let events): continuation.yield(events)
                case .failure(let error): continuation.finish(throwing: error)
                }
            }
            continuation.yield(state.events)
        }

        return stream
    }

    func add(_ events: [PlanEvent]) throws {
        try FakeWriteError.throwIf(failsWrites)

        let stored = events.map { event in
            var stored = event
            stored.id = event.id ?? UUID().uuidString
            return stored
        }
        change { $0.append(contentsOf: stored) }
    }

    func update(_ event: PlanEvent) throws {
        try FakeWriteError.throwIf(failsWrites)

        change { events in
            guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }

            events[index] = event
        }
    }

    func delete(id: String) throws {
        try FakeWriteError.throwIf(failsWrites)

        change { $0.removeAll { $0.id == id } }
    }

    func failListeners() {
        let observers = state.withLock { $0.observers.values }

        for observer in observers {
            observer(.failure(FakeListenerError()))
        }
    }

    private func change(_ apply: (inout [PlanEvent]) -> Void) {
        state.withLock { state in
            apply(&state.events)

            for observer in state.observers.values {
                observer(.success(state.events))
            }
        }
    }
}
#endif
