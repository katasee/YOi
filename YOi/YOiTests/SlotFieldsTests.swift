import FirebaseFirestore
import Testing
@testable import YOi

struct SlotFieldsTests {
    private let booking = SlotBooking(guest: .client(id: "a"), service: nil)

    @Test func onlyAWriteThatSawTheOnlineBookingRemovesTheFlag() {
        #expect(SlotFields.booked(booking, sawOnlineBooking: true)["bookedOnline"] is FieldValue)
        #expect(SlotFields.cleared(sawOnlineBooking: true)["bookedOnline"] is FieldValue)
        #expect(SlotFields.booked(booking, sawOnlineBooking: false)["bookedOnline"] == nil)
        #expect(SlotFields.cleared(sawOnlineBooking: false)["bookedOnline"] == nil)
    }

    @Test func bookingSetsOneGuestAndDeletesTheOther() {
        let fields = SlotFields.booked(booking, sawOnlineBooking: false)

        #expect(fields["clientId"] as? String == "a")
        #expect(fields["note"] is FieldValue)
    }
}
