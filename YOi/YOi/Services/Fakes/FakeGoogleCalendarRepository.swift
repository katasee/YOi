import Synchronization

#if DEBUG
final class FakeGoogleCalendarRepository: GoogleCalendarRepository {
    private struct State {
        var session: String?
        var connectEmail: String?
        var connectError: GoogleCalendarError?
        var failsCalendars = false
        var calendarList: [ExternalCalendar]
        var disconnectCount = 0
    }

    private let state: Mutex<State>

    init(session: String? = nil, calendars: [ExternalCalendar] = []) {
        state = Mutex(State(session: session, calendarList: calendars))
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

    var failsCalendars: Bool {
        get { state.withLock { $0.failsCalendars } }
        set { state.withLock { $0.failsCalendars = newValue } }
    }

    var calendarList: [ExternalCalendar] {
        get { state.withLock { $0.calendarList } }
        set { state.withLock { $0.calendarList = newValue } }
    }

    var disconnectCount: Int {
        state.withLock { $0.disconnectCount }
    }

    func restore() async -> String? {
        session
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
            guard state.failsCalendars == false, state.session != nil else { throw GoogleCalendarError.unavailable }

            return state.calendarList
        }
    }

    func disconnect() async {
        state.withLock { state in
            state.session = nil
            state.disconnectCount += 1
        }
    }
}
#endif
