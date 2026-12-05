import Testing
@testable import YOi

struct SlotBookingTests {
    @Test func aClientWinsOverANote() {
        let slot = Slot(
            date: "2026-12-04",
            time: "10:00",
            clientId: "a",
            note: "Аня"
        )

        #expect(slot.guest == .client(id: "a"))
        #expect(slot.isBooked)
    }

    @Test func aNoteAloneIsTheGuest() {
        let slot = Slot(
            date: "2026-12-04",
            time: "10:00",
            note: "Аня"
        )

        #expect(slot.guest == .note("Аня"))
        #expect(slot.isBooked)
    }

    @Test func aWindowWithoutAGuestIsFree() {
        let slot = Slot(date: "2026-12-04", time: "10:00")

        #expect(slot.guest == nil)
        #expect(slot.isBooked == false)
    }
}
