import Foundation
import Testing
@testable import YOi

struct ServerBookingPageRepositoryTests {
    @Test func returnsTheServersPage() async throws {
        let recorder = RecordingFetch([(200, Self.answer)])
        var typed = page
        typed.socials = [BookingSocial(network: .instagram, contact: "https://instagram.com/anna")]

        let saved = try await repository(recorder).save(typed)

        #expect(saved.socials == [BookingSocial(network: .instagram, contact: "anna")])
    }

    @Test func sendsTheDeviceTimeZone() async throws {
        let recorder = RecordingFetch([(200, Self.answer)])

        _ = try await repository(recorder).save(page)
        let body = try #require(recorder.requests.first?.httpBody)
        let sent = try JSONDecoder().decode(BookingPageDocument.self, from: body)

        #expect(sent.timeZone == "Europe/Kyiv")
    }

    @Test(arguments: [
        (409, #"{"code":"slug-taken"}"#, BookingPageError.slugTaken),
        (409, #"{"code":"slug-locked"}"#, .generic),
        (422, #"{"code":"no-offered-service"}"#, .generic),
        (400, #"{"code":"invalid","field":"slug"}"#, .invalid(.slug)),
        (400, #"{"code":"invalid","field":"displayName"}"#, .invalid(.displayName)),
        (400, #"{"code":"invalid","field":"specialty"}"#, .invalid(.specialty)),
        (400, #"{"code":"invalid","field":"about"}"#, .invalid(.about)),
        (400, #"{"code":"invalid","field":"address"}"#, .invalid(.address)),
        (400, #"{"code":"invalid","field":"viber"}"#, .invalid(.social(.viber))),
        (400, #"{"code":"invalid","field":"timeZone"}"#, .generic),
        (400, "", .generic),
        (401, "", .generic),
        (503, "", .generic)
    ])
    func mapsRefusals(
        status: Int,
        body: String,
        error: BookingPageError
    ) async {
        let recorder = RecordingFetch([(status, body)])

        await #expect(throws: error) {
            try await repository(recorder).save(page)
        }
    }

    @Test func offlineIsNetwork() async {
        let repository = ServerBookingPageRepository(
            accountRepository: FakeAccountRepository(password: "p"),
            api: YOiAPI(webService: WebService { _ in throw URLError(.notConnectedToInternet) })
        )

        await #expect(throws: BookingPageError.network) {
            try await repository.save(page)
        }
    }

    @Test func offlineTokenIsNetwork() async {
        let repository = ServerBookingPageRepository(
            accountRepository: FailingAccountRepository(error: .network)
        )

        await #expect(throws: BookingPageError.network) {
            try await repository.save(page)
        }
    }

    @Test func noTokenSendsNothing() async {
        let recorder = RecordingFetch([(200, Self.answer)])
        let repository = ServerBookingPageRepository(
            accountRepository: FailingAccountRepository(error: .requiresRecentLogin),
            api: YOiAPI(webService: WebService { recorder.respond(to: $0) })
        )

        await #expect(throws: BookingPageError.generic) {
            try await repository.save(page)
        }
        #expect(recorder.requests.isEmpty)
    }

    @Test(arguments: [true, false])
    func passesOnTheSlugAnswer(isFree: Bool) async throws {
        let recorder = RecordingFetch([(200, #"{"isFree":\#(isFree)}"#)])

        let answer = try await repository(recorder).isSlugFree("anna")

        #expect(answer == isFree)
    }

    @Test func aFailedSlugCheckIsAPageError() async {
        let recorder = RecordingFetch([(503, "")])

        await #expect(throws: BookingPageError.generic) {
            try await repository(recorder).isSlugFree("anna")
        }
    }

    private static let answer = """
    {
        "isEnabled": true,
        "slug": "anna",
        "displayName": "Anna",
        "socials": {"instagram": "anna"},
        "timeZone": "Europe/Kyiv"
    }
    """

    private var page: BookingPage {
        BookingPage(isEnabled: true, slug: "anna", displayName: "Anna")
    }

    private func repository(_ recorder: RecordingFetch) -> ServerBookingPageRepository {
        ServerBookingPageRepository(
            accountRepository: FakeAccountRepository(password: "p"),
            api: YOiAPI(webService: WebService { recorder.respond(to: $0) }),
            timeZone: { "Europe/Kyiv" }
        )
    }
}
