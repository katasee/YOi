import Foundation

struct GoogleCalendarAPI: Sendable {
    typealias Fetch = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private static let calendarListURL = URL(string: "https://www.googleapis.com/calendar/v3/users/me/calendarList")!

    private let fetch: Fetch

    init(fetch: @escaping Fetch = { try await URLSession.shared.data(for: $0) }) {
        self.fetch = fetch
    }

    func calendarList(accessToken: String) async throws -> [GoogleCalendarList.Entry] {
        var entries: [GoogleCalendarList.Entry] = []
        var pageToken: String?

        repeat {
            let page = try await calendarListPage(accessToken: accessToken, pageToken: pageToken)
            entries += page.items ?? []
            pageToken = page.nextPageToken
        } while pageToken != nil

        return entries
    }

    private func calendarListPage(accessToken: String, pageToken: String?) async throws -> GoogleCalendarList {
        let request = calendarListRequest(accessToken: accessToken, pageToken: pageToken)
        let (data, response) = try await fetch(request)

        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            throw GoogleCalendarError.unavailable
        }

        return try JSONDecoder().decode(GoogleCalendarList.self, from: data)
    }

    private func calendarListRequest(accessToken: String, pageToken: String?) -> URLRequest {
        var query = [
            URLQueryItem(name: "minAccessRole", value: "reader"),
            URLQueryItem(name: "maxResults", value: "250")
        ]

        if let pageToken {
            query.append(URLQueryItem(name: "pageToken", value: pageToken))
        }

        var request = URLRequest(url: Self.calendarListURL.appending(queryItems: query))
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        return request
    }
}
