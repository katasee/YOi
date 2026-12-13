import Testing
@testable import YOi

struct ClientFormFieldsTests {
    @Test func offersAllThreeWithoutPhone() {
        #expect(fields(phone: "").offeredMessengers == [.whatsapp, .viber, .telegram])
    }

    @Test func offersAllThreeForInstagramHandle() {
        #expect(fields(phone: "600 1").offeredMessengers == [.whatsapp, .viber, .telegram])
    }

    @Test func hidesTelegramWhenHandleIsTelegram() {
        #expect(fields(phone: "600 1", network: .telegram).offeredMessengers == [.whatsapp, .viber])
    }

    @Test func toggleAddsThenRemoves() {
        var form = fields(phone: "600 1")
        form.toggle(.viber)
        let added = form.messengers
        form.toggle(.viber)

        #expect(added == [.viber])
        #expect(form.messengers.isEmpty)
    }

    private func fields(phone: String, network: ClientNetwork = .instagram) -> ClientFormFields {
        ClientFormFields(
            network: network,
            phone: phone,
            country: .poland
        )
    }
}
