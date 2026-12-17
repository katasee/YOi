import Foundation
import Synchronization

#if DEBUG
final class FakeGoogleCalendarRepository: GoogleCalendarRepository {
    private struct State {
        var session: String?
        var connectEmail: String?
        var connectError: GoogleCalendarError?
        var readError: GoogleCalendarError?
        var calendarList: [ExternalCalendar]
        var eventsByCalendar: [String: [ExternalEvent]]
        var eventsDelay: Duration?
        var eventsCount = 0
        var disconnectCount = 0

        func checkRead() throws {
            if let readError {
                throw readError
            }

            guard session != nil else { throw GoogleCalendarError.expired }
        }
    }

    private let state: Mutex<State>

    init(
        session: String? = nil,
        calendars: [ExternalCalendar] = [],
        eventsByCalendar: [String: [ExternalEvent]] = [:]
    ) {
        state = Mutex(
            State(
                session: session,
                calendarList: calendars,
                eventsByCalendar: eventsByCalendar
            )
        )
    }

    var account: String? {
        session
    }

    var session: String? {
        get { state.withLock { $0.session } }
        set { state.withLock { $0.session = newValue } }
    }

    var connectEmail: String? {
        get { state.withLock { $0.connectEmail } }
        set { state.withLock { $0.connectEmail = newValue } }
    }

    var connectError: GoogleCalendarError? {
        get { state.withLock { $0.connectError } }
        set { state.withLock { $0.connectError = newValue } }
    }

    var readError: GoogleCalendarError? {
        get { state.withLock { $0.readError } }
        set { state.withLock { $0.readError = newValue } }
    }

    var calendarList: [ExternalCalendar] {
        get { state.withLock { $0.calendarList } }
        set { state.withLock { $0.calendarList = newValue } }
    }

    var eventsByCalendar: [String: [ExternalEvent]] {
        get { state.withLock { $0.eventsByCalendar } }
        set { state.withLock { $0.eventsByCalendar = newValue } }
    }

    var eventsDelay: Duration? {
        get { state.withLock { $0.eventsDelay } }
        set { state.withLock { $0.eventsDelay = newValue } }
    }

    var eventsCount: Int {
        state.withLock { $0.eventsCount }
    }

    var disconnectCount: Int {
        state.withLock { $0.disconnectCount }
    }

    func connect() async throws -> String? {
        try state.withLock { state in
            if let error = state.connectError {
                throw error
            }

            if let email = state.connectEmail {
                state.session = email
            }

            return state.connectEmail
        }
    }

    func calendars() async throws -> [ExternalCalendar] {
        try state.withLock { state in
            try state.checkRead()
            return state.calendarList
        }
    }

    func events(in calendars: [ExternalCalendar], from start: Date, to end: Date) async throws -> [ExternalEvent] {
        let (events, delay) = try state.withLock { state in
            state.eventsCount += 1
            try state.checkRead()
            return (calendars.flatMap { state.eventsByCalendar[$0.id] ?? [] }, state.eventsDelay)
        }

        if let delay {
            try? await Task.sleep(for: delay)
        }

        return events
    }

    func disconnect() async {
        state.withLock { state in
            state.session = nil
            state.disconnectCount += 1
        }
    }
}
#endif
