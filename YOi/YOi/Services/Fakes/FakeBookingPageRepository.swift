import Foundation
import Synchronization

#if DEBUG
final class FakeBookingPageRepository: BookingPageRepository {
    private struct State {
        var saved: [BookingPage] = []
        var saveError: BookingPageError?
        var saveDelay: Duration?
    }

    private let collection: FakeCollection<BookingPage>
    private let state = Mutex(State())

    init(page: BookingPage? = nil) {
        collection = FakeCollection(page.map { [$0] } ?? [])
    }

    var page: BookingPage? {
        collection.elements.first
    }

    var saved: [BookingPage] {
        state.withLock { $0.saved }
    }

    var saveError: BookingPageError? {
        get { state.withLock { $0.saveError } }
        set { state.withLock { $0.saveError = newValue } }
    }

    var saveDelay: Duration? {
        get { state.withLock { $0.saveDelay } }
        set { state.withLock { $0.saveDelay = newValue } }
    }

    func observePage() -> AsyncThrowingStream<BookingPage?, Error> {
        collection.observe { $0.first }
    }

    func save(_ page: BookingPage) async throws -> BookingPage {
        let (error, delay) = state.withLock { state in
            if state.saveError == nil {
                state.saved.append(page)
            }

            return (state.saveError, state.saveDelay)
        }

        if let delay {
            try? await Task.sleep(for: delay)
        }

        if let error {
            throw error
        }

        push(page)
        return page
    }

    func push(_ page: BookingPage?) {
        try? collection.write { $0 = page.map { [$0] } ?? [] }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
