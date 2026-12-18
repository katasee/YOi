import Observation

@MainActor
@Observable
final class NotificationTaps {
    private(set) var opensToday = false

    func received() {
        opensToday = true
    }

    func consume() {
        opensToday = false
    }
}
