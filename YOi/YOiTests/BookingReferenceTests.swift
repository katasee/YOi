import Testing
@testable import YOi

struct BookingReferenceTests {
    private static let booking = [
        "notificationId": "n",
        "clientId": "a",
        "date": "2026-12-28",
        "time": "14:00"
    ]

    @Test func readsThePush() {
        let reference = BookingReference(userInfo: ["aps": ["sound": "default"], "booking": Self.booking])

        #expect(reference == BookingReference(
            notificationId: "n",
            clientId: "a",
            date: "2026-12-28",
            time: "14:00"
        ))
    }

    @Test(arguments: ["notificationId", "clientId", "date", "time"])
    func aMissingOrEmptyFieldIsNoBooking(field: String) {
        var missing = Self.booking
        missing[field] = nil
        var empty = Self.booking
        empty[field] = ""

        #expect(BookingReference(userInfo: ["booking": missing]) == nil)
        #expect(BookingReference(userInfo: ["booking": empty]) == nil)
    }

    @Test func anotherNotificationIsNoBooking() {
        #expect(BookingReference(userInfo: [:]) == nil)
    }
}
