import Foundation
import Synchronization

#if DEBUG
final class FakeBookingPageRepository: BookingPageRepository {
    private struct State {
        var saved: [BookingPage] = []
        var saveError: BookingPageError?
        var saveDelay: Duration?
        var takenSlugs: Set<String> = []
        var checkedSlugs: [String] = []
        var checkError: BookingPageError?
        var checkDelay: Duration?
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

    var checkedSlugs: [String] {
        state.withLock { $0.checkedSlugs }
    }

    var takenSlugs: Set<String> {
        get { state.withLock { $0.takenSlugs } }
        set { state.withLock { $0.takenSlugs = newValue } }
    }

    var checkError: BookingPageError? {
        get { state.withLock { $0.checkError } }
        set { state.withLock { $0.checkError = newValue } }
    }

    var checkDelay: Duration? {
        get { state.withLock { $0.checkDelay } }
        set { state.withLock { $0.checkDelay = newValue } }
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

    func isSlugFree(_ slug: String) async throws -> Bool {
        let (isFree, error, delay) = state.withLock { state in
            state.checkedSlugs.append(slug)

            return (state.takenSlugs.contains(slug) == false, state.checkError, state.checkDelay)
        }

        if let delay {
            try? await Task.sleep(for: delay)
        }

        if let error {
            throw error
        }

        return isFree
    }

    func push(_ page: BookingPage?) {
        try? collection.write { $0 = page.map { [$0] } ?? [] }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
