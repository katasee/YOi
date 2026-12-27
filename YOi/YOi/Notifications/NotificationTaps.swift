import Observation

@MainActor
@Observable
final class NotificationTaps {
    private(set) var opensToday = false
    private(set) var booking: BookingReference?

    func received() {
        booking = nil
        opensToday = true
    }

    func received(_ booking: BookingReference) {
        opensToday = false
        self.booking = booking
    }

    func consume() {
        opensToday = false
        booking = nil
    }
}
