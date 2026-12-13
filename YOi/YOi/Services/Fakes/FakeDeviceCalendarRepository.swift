import Foundation
import Synchronization

#if DEBUG
final class FakeDeviceCalendarRepository: DeviceCalendarRepository {
    private struct State {
        var access: CalendarAccess
        var grantsAccess = true
        var calendarList: [ExternalCalendar]
        var eventsByCalendar: [String: [ExternalEvent]]
        var eventsDelay: Duration?
        var requestCount = 0
        var observers: [UUID: AsyncStream<Void>.Continuation] = [:]
    }

    private let state: Mutex<State>

    init(
        access: CalendarAccess = .notDetermined,
        calendars: [ExternalCalendar] = [],
        eventsByCalendar: [String: [ExternalEvent]] = [:]
    ) {
        state = Mutex(State(access: access, calendarList: calendars, eventsByCalendar: eventsByCalendar))
    }

    var access: CalendarAccess {
        get { state.withLock { $0.access } }
        set { state.withLock { $0.access = newValue } }
    }

    var grantsAccess: Bool {
        get { state.withLock { $0.grantsAccess } }
        set { state.withLock { $0.grantsAccess = newValue } }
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

    var requestCount: Int {
        state.withLock { $0.requestCount }
    }

    func requestAccess() async -> Bool {
        state.withLock { state in
            state.requestCount += 1
            state.access = state.grantsAccess ? .granted : .denied
            return state.grantsAccess
        }
    }

    func calendars() -> [ExternalCalendar] {
        calendarList
    }

    func events(calendarIds: Set<String>, from start: Date, to end: Date) async -> [ExternalEvent] {
        if let eventsDelay {
            try? await Task.sleep(for: eventsDelay)
        }

        let events = eventsByCalendar
        return calendarIds.sorted().flatMap { events[$0] ?? [] }
    }

    func changes() -> AsyncStream<Void> {
        let key = UUID()
        let (stream, continuation) = AsyncStream.makeStream(
            of: Void.self,
            bufferingPolicy: .bufferingNewest(1)
        )

        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { $0.observers[key] = nil }
        }
        state.withLock { $0.observers[key] = continuation }

        return stream
    }

    func sendChange() {
        let observers = state.withLock { Array($0.observers.values) }

        for observer in observers {
            observer.yield()
        }
    }
}
#endif
