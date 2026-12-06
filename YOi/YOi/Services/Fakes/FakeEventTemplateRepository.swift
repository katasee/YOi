import Foundation
import Synchronization

#if DEBUG
final class FakeEventTemplateRepository: EventTemplateRepository {
    private struct State {
        var templates: [EventTemplate]
        var observers: [UUID: (Result<[EventTemplate], any Error>) -> Void] = [:]
        var failsWrites = false
    }

    private let state: Mutex<State>

    init(templates: [EventTemplate] = []) {
        state = Mutex(State(templates: templates))
    }

    var templates: [EventTemplate] {
        state.withLock { $0.templates }
    }

    var failsWrites: Bool {
        get { state.withLock { $0.failsWrites } }
        set { state.withLock { $0.failsWrites = newValue } }
    }

    func observeTemplates() -> AsyncThrowingStream<[EventTemplate], Error> {
        observe { $0 }
    }

    func observeTemplate(id: String) -> AsyncThrowingStream<EventTemplate?, Error> {
        observe { templates in templates.first { $0.id == id } }
    }

    func add(_ template: EventTemplate) throws {
        try FakeWriteError.throwIf(failsWrites)

        var stored = template
        stored.id = template.id ?? UUID().uuidString
        change { $0.append(stored) }
    }

    func update(_ template: EventTemplate) throws {
        try FakeWriteError.throwIf(failsWrites)

        change { templates in
            guard let index = templates.firstIndex(where: { $0.id == template.id }) else { return }

            templates[index] = template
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

    private func observe<Value>(_ read: @escaping ([EventTemplate]) -> Value) -> AsyncThrowingStream<Value, Error> {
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
                case .success(let templates): continuation.yield(read(templates))
                case .failure(let error): continuation.finish(throwing: error)
                }
            }
            continuation.yield(read(state.templates))
        }

        return stream
    }

    private func change(_ apply: (inout [EventTemplate]) -> Void) {
        state.withLock { state in
            apply(&state.templates)

            for observer in state.observers.values {
                observer(.success(state.templates))
            }
        }
    }
}
#endif
