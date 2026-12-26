import Foundation
import Testing
@testable import YOi

struct CancelNoticeTests {
    private let now = TestDate.make(2026, 12, 10, 12)

    @Test func clientWithAProfileGetsTheMessage() throws {
        let notice = try #require(makeNotice(client: client(instagram: "anya")))

        #expect(notice.guestName == "Аня")
        #expect(notice.message == BookingMessage.cancelled(date: "2026-12-11", time: "10:00"))
        #expect(notice.contacts == [.instagramProfile(handle: "anya")])
    }

    @Test func phoneAloneIsEnough() {
        #expect(makeNotice(client: client(phone: "+48123456789")) != nil)
    }

    @Test func clientWithoutContactsGetsNone() {
        #expect(makeNotice(client: client()) == nil)
    }

    @Test func noClientGetsNone() {
        #expect(makeNotice(client: nil) == nil)
    }

    @Test func pastBookingGetsNone() {
        #expect(makeNotice(date: "2026-12-09", client: client(instagram: "anya")) == nil)
    }

    private func makeNotice(date: String = "2026-12-11", client: Client?) -> CancelNotice? {
        CancelNotice(
            slot: Slot(date: date, time: "10:00", clientId: "a"),
            guestName: "Аня",
            client: client,
            now: now
        )
    }

    private func client(instagram: String? = nil, phone: String? = nil) -> Client {
        Client(
            id: "a",
            name: "Аня",
            instagram: instagram,
            phone: phone,
            createdAt: now
        )
    }
}
