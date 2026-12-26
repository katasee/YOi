import Foundation
import Testing
@testable import YOi

struct BookingPageDocumentTests {
    @Test func emptyFieldsAreLeftOut() throws {
        let document = BookingPageDocument(
            page: BookingPage(slug: "anna", displayName: "Anna"),
            timeZone: "Europe/Kyiv"
        )

        let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(document)) as? [String: Any]

        #expect(json?.keys.sorted() == ["displayName", "isEnabled", "slug", "timeZone"])
    }

    @Test func socialsKeepOneOrder() throws {
        let json = """
        {
            "isEnabled": true,
            "slug": "anna",
            "displayName": "Anna",
            "socials": {"viber": "+380501234567", "tiktok": "anna", "instagram": "anna.brows"},
            "timeZone": "Europe/Kyiv"
        }
        """

        let document = try JSONDecoder().decode(BookingPageDocument.self, from: Data(json.utf8))

        #expect(document.page.socials == [
            BookingSocial(network: .instagram, contact: "anna.brows"),
            BookingSocial(network: .viber, contact: "+380501234567")
        ])
    }

    @Test func aFullPageSurvivesTheRoundTrip() {
        let page = BookingPage(
            isEnabled: true,
            slug: "anna",
            displayName: "Anna",
            specialty: "Brows",
            about: "Six years",
            address: "Kyiv",
            socials: [BookingSocial(network: .telegram, contact: "anna")]
        )

        #expect(BookingPageDocument(page: page, timeZone: "Europe/Kyiv").page == page)
    }
}
