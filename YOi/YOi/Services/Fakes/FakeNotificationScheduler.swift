import Synchronization

#if DEBUG
final class FakeNotificationScheduler: NotificationScheduler {
    private struct State {
        var access: NotificationAccess
        var grantsAccess = true
        var scheduled: [DigestNotification] = []
        var replaceCount = 0
        var removeCount = 0
    }

    private let state: Mutex<State>

    init(access: NotificationAccess = .notDetermined) {
        state = Mutex(State(access: access))
    }

    var accessValue: NotificationAccess {
        get { state.withLock { $0.access } }
        set { state.withLock { $0.access = newValue } }
    }

    var grantsAccess: Bool {
        get { state.withLock { $0.grantsAccess } }
        set { state.withLock { $0.grantsAccess = newValue } }
    }

    var scheduled: [DigestNotification] {
        state.withLock { $0.scheduled }
    }

    var replaceCount: Int {
        state.withLock { $0.replaceCount }
    }

    var removeCount: Int {
        state.withLock { $0.removeCount }
    }

    func access() async -> NotificationAccess {
        accessValue
    }

    func requestAccess() async -> Bool {
        state.withLock { state in
            state.access = state.grantsAccess ? .granted : .denied
            return state.grantsAccess
        }
    }

    func replaceDigests(with notifications: [DigestNotification]) async {
        state.withLock { state in
            state.scheduled = notifications
            state.replaceCount += 1
        }
    }

    func removeDigests() async {
        state.withLock { state in
            state.scheduled = []
            state.removeCount += 1
        }
    }
}
#endif
