import Foundation
import Testing
@testable import YOi

struct ClientHandleTests {
    @Test(arguments: [
        ("@Anna_K", "anna_k"),
        ("https://t.me/Anna_K?x=1", "anna_k"),
        ("telegram.me/anna_k", "anna_k"),
        ("anna.k-1", "annak1"),
        (String(repeating: "a", count: 40), String(repeating: "a", count: 32))
    ])
    func normalizedTelegram(text: String, expected: String) {
        #expect(Client.normalizedHandle(text, network: .telegram) == expected)
    }

    @Test func normalizedInstagramKeepsDots() {
        #expect(Client.normalizedHandle("instagram.com/Anna.Nails/", network: .instagram) == "anna.nails")
    }

    @Test func handlePrefersInstagram() {
        #expect(client(instagram: "a", telegram: "b").handle == ClientHandle(network: .instagram, value: "a"))
        #expect(client(instagram: "", telegram: "b").handle == ClientHandle(network: .telegram, value: "b"))
    }

    @Test func nicknameHasAt() {
        #expect(client(telegram: "anna_k").handle?.nickname == "@anna_k")
    }

    @Test func unknownMessengerIsIgnored() {
        #expect(client(messengers: ["signal", "viber", "whatsapp"]).reachableMessengers == [.whatsapp, .viber])
    }

    @Test func searchMatchesTelegramHandle() {
        #expect(client(telegram: "anna_k").matches("@anna"))
    }

    @Test func displayNameFallsBackToTelegram() {
        #expect(client(telegram: "anna_k").displayName == "@anna_k")
    }

    private func client(
        instagram: String? = nil,
        telegram: String? = nil,
        messengers: [String]? = nil
    ) -> Client {
        Client(
            id: "c1",
            name: nil,
            instagram: instagram,
            telegram: telegram,
            phone: nil,
            messengers: messengers,
            createdAt: TestDate.make(2026, 11, 1)
        )
    }
}
