import Foundation

struct YOiAPI: Sendable {
    private struct SlugAvailability: Decodable {
        let isFree: Bool
    }

    private static let baseURL = URL(string: "https://api.getyoi.app")!
    private static let timeout: TimeInterval = 30

    private let webService: WebService

    init(webService: WebService = WebService()) {
        self.webService = webService
    }

    func deleteAccount(idToken: String) async throws {
        let resource = Resource<Void>(
            url: Self.baseURL.appending(path: "account"),
            method: .delete,
            token: idToken,
            timeout: Self.timeout
        )

        try await webService.call(resource)
    }

    func saveBookingPage(_ document: BookingPageDocument, idToken: String) async throws -> BookingPageDocument {
        let resource = Resource<BookingPageDocument>(
            url: Self.baseURL.appending(path: "booking-page"),
            method: .put(try JSONEncoder().encode(document)),
            token: idToken,
            timeout: Self.timeout
        )

        return try await webService.call(resource)
    }

    func isSlugFree(_ slug: String, idToken: String) async throws -> Bool {
        let resource = Resource<SlugAvailability>(
            url: Self.baseURL.appending(path: "booking-page/slugs/\(slug)"),
            token: idToken,
            timeout: Self.timeout
        )

        return try await webService.call(resource).isFree
    }
}
