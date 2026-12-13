import Foundation
import Testing
@testable import YOi

struct ClientContactTests {
    private static let phone = "+48600123456"

    @Test func contactsOrder() {
        let contacts = client(
            instagram: "anna",
            phone: Self.phone,
            messengers: ["telegram", "viber", "whatsapp"]
        ).contacts

        #expect(contacts == [
            .instagramProfile(handle: "anna"),
            .whatsapp(phone: Self.phone),
            .viber(phone: Self.phone),
            .telegram(phone: Self.phone),
            .call(phone: Self.phone),
            .sms(phone: Self.phone)
        ])
    }

    @Test func telegramHandleWinsOverTelegramPhone() {
        let contacts = client(
            telegram: "anna_k",
            phone: Self.phone,
            messengers: ["telegram"]
        ).contacts

        #expect(contacts == [.telegramProfile(username: "anna_k"), .call(phone: Self.phone), .sms(phone: Self.phone)])
    }

    @Test func messengersNeedPhone() {
        #expect(client(messengers: ["whatsapp"]).contacts.isEmpty)
    }

    @Test(arguments: [
        (ClientContact.whatsapp(phone: phone), "https://wa.me/48600123456"),
        (ClientContact.viber(phone: phone), "viber://chat?number=%2B48600123456"),
        (ClientContact.telegram(phone: phone), "https://t.me/+48600123456"),
        (ClientContact.telegramProfile(username: "anna_k"), "https://t.me/anna_k")
    ])
    func urls(contact: ClientContact, expected: String) {
        #expect(contact.url?.absoluteString == expected)
    }

    @Test func whatsappCarriesText() {
        let url = ClientContact.whatsapp(phone: Self.phone).url(message: "a b")

        #expect(url?.absoluteString == "https://wa.me/48600123456?text=a%20b")
    }

    @Test func newContactsCarryMessage() {
        let contacts: [ClientContact] = [
            .telegramProfile(username: "anna_k"),
            .whatsapp(phone: Self.phone),
            .viber(phone: Self.phone),
            .telegram(phone: Self.phone)
        ]

        #expect(contacts.allSatisfy { $0.canCarryMessage })
    }

    private func client(
        instagram: String? = nil,
        telegram: String? = nil,
        phone: String? = nil,
        messengers: [String]? = nil
    ) -> Client {
        Client(
            id: "c1",
            name: "Anna",
            instagram: instagram,
            telegram: telegram,
            phone: phone,
            messengers: messengers,
            createdAt: TestDate.make(2026, 11, 1)
        )
    }
}
