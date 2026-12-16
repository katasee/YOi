import Foundation

private protocol GooglePage: Decodable {
    associatedtype Item

    var items: [Item]? { get }
    var nextPageToken: String? { get }
}

extension GoogleCalendarList: GooglePage {}

extension GoogleEventList: GooglePage {}

struct GoogleCalendarAPI: Sendable {
    typealias Fetch = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private static let baseURL = URL(string: "https://www.googleapis.com/calendar/v3")!

    private let fetch: Fetch

    init(fetch: @escaping Fetch = { try await URLSession.shared.data(for: $0) }) {
        self.fetch = fetch
    }

    func calendarList(accessToken: String) async throws -> [GoogleCalendarList.Entry] {
        try await allPages(
            of: GoogleCalendarList.self,
            url: Self.baseURL.appending(path: "users/me/calendarList"),
            query: [
                URLQueryItem(name: "minAccessRole", value: "reader"),
                URLQueryItem(name: "maxResults", value: "250")
            ],
            accessToken: accessToken
        )
    }

    func events(
        calendarId: String,
        from start: Date,
        to end: Date,
        accessToken: String
    ) async throws -> [GoogleEventList.Entry] {
        let url = Self.baseURL
            .appending(path: "calendars")
            .appending(component: calendarId)
            .appending(path: "events")

        return try await allPages(
            of: GoogleEventList.self,
            url: url,
            query: [
                URLQueryItem(name: "singleEvents", value: "true"),
                URLQueryItem(name: "maxResults", value: "2500"),
                URLQueryItem(name: "timeMin", value: start.formatted(.iso8601)),
                URLQueryItem(name: "timeMax", value: end.formatted(.iso8601))
            ],
            accessToken: accessToken
        )
    }

    private func allPages<Page: GooglePage>(
        of page: Page.Type,
        url: URL,
        query: [URLQueryItem],
        accessToken: String
    ) async throws -> [Page.Item] {
        var items: [Page.Item] = []
        var pageToken: String?

        repeat {
            let pageQuery = query + (pageToken.map { [URLQueryItem(name: "pageToken", value: $0)] } ?? [])
            let next: Page = try await get(url.appending(queryItems: pageQuery), accessToken: accessToken)
            items += next.items ?? []
            pageToken = next.nextPageToken
        } while pageToken != nil

        return items
    }

    private func get<Page: Decodable>(_ url: URL, accessToken: String) async throws -> Page {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await fetch(request)

        switch (response as? HTTPURLResponse)?.statusCode {
        case .some(200..<300):
            return try JSONDecoder().decode(Page.self, from: data)
        case .some(401):
            throw GoogleCalendarError.expired
        default:
            throw GoogleCalendarError.unavailable
        }
    }
}
