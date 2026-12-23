import FirebaseFirestore
import Testing
@testable import YOi

struct SlotFieldsTests {
    private let booking = SlotBooking(guest: .client(id: "a"), service: nil)

    @Test func onlyKnowingWritesRemoveTheOnlineFlag() {
        #expect(SlotFields.booked(booking)["bookedOnline"] == nil)
        #expect(SlotFields.rebooked(booking)["bookedOnline"] is FieldValue)
        #expect(SlotFields.cleared["bookedOnline"] is FieldValue)
    }

    @Test func bookingSetsOneGuestAndDeletesTheOther() {
        let fields = SlotFields.booked(booking)

        #expect(fields["clientId"] as? String == "a")
        #expect(fields["note"] is FieldValue)
    }
}
