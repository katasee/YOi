import Foundation
import Testing
@testable import YOi

struct GoogleCalendarAPITests {
    @Test func followsPageTokens() async throws {
        let recorder = RecordingFetch([
            (200, #"{"items":[{"id":"a","summary":"A","accessRole":"owner"}],"nextPageToken":"p2"}"#),
            (200, #"{"items":[{"id":"b","summary":"B","accessRole":"reader"}]}"#)
        ])

        let entries = try await api(recorder).calendarList(accessToken: "token")

        #expect(entries.map(\.id) == ["a", "b"])
        #expect(recorder.requests.count == 2)
        #expect(query(recorder.requests.last, "pageToken") == "p2")
    }

    @Test func requestAsksReaderCalendarsAndBearer() async throws {
        let recorder = RecordingFetch([(200, #"{"kind":"calendar#calendarList"}"#)])

        let entries = try await api(recorder).calendarList(accessToken: "token")
        let request = recorder.requests.first

        #expect(entries.isEmpty)
        #expect(request?.url?.host() == "www.googleapis.com")
        #expect(request?.url?.path() == "/calendar/v3/users/me/calendarList")
        #expect(query(request, "minAccessRole") == "reader")
        #expect(query(request, "maxResults") == "250")
        #expect(query(request, "pageToken") == nil)
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    @Test func eventsRequestReadsSingleEventsInRange() async throws {
        let recorder = RecordingFetch([(200, #"{"items":[{"id":"e1"}]}"#)])
        let from = TestDate.make(2026, 10, 1)
        let to = TestDate.make(2027, 12, 16)

        let entries = try await api(recorder).events(
            calendarId: "en.polish#holiday@group.v.calendar.google.com",
            from: from,
            to: to,
            accessToken: "token"
        )
        let request = recorder.requests.first

        #expect(entries.map(\.id) == ["e1"])
        #expect(request?.url?.absoluteString.contains("/calendar/v3/calendars/en.polish%23holiday@group.v.calendar.google.com/events?") == true)
        #expect(query(request, "singleEvents") == "true")
        #expect(query(request, "maxResults") == "2500")
        #expect(query(request, "timeMin") == from.formatted(.iso8601))
        #expect(query(request, "timeMax") == to.formatted(.iso8601))
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    @Test func eventsFollowPageTokens() async throws {
        let recorder = RecordingFetch([
            (200, #"{"items":[{"id":"a"}],"nextPageToken":"p2"}"#),
            (200, #"{"items":[{"id":"b"}]}"#)
        ])

        let entries = try await events(api(recorder))

        #expect(entries.map(\.id) == ["a", "b"])
        #expect(query(recorder.requests.last, "pageToken") == "p2")
    }

    @Test func unauthorizedThrowsItsStatus() async {
        let body = #"{"error":{"code":401}}"#
        let lists = RecordingFetch([(401, body)])
        let events = RecordingFetch([(401, body)])
        let unauthorized = HTTPError.status(401, body: Data(body.utf8))

        await #expect(throws: unauthorized) {
            try await api(lists).calendarList(accessToken: "token")
        }
        await #expect(throws: unauthorized) {
            try await self.events(api(events))
        }
    }

    @Test func serverErrorThrowsItsStatus() async {
        let lists = RecordingFetch([(500, "")])
        let events = RecordingFetch([(500, "")])

        await #expect(throws: HTTPError.status(500)) {
            try await api(lists).calendarList(accessToken: "token")
        }
        await #expect(throws: HTTPError.status(500)) {
            try await self.events(api(events))
        }
    }

    private func events(_ api: GoogleCalendarAPI) async throws -> [GoogleEventList.Entry] {
        try await api.events(
            calendarId: "kate",
            from: TestDate.make(2026, 10, 1),
            to: TestDate.make(2027, 12, 16),
            accessToken: "token"
        )
    }

    private func api(_ recorder: RecordingFetch) -> GoogleCalendarAPI {
        GoogleCalendarAPI(webService: WebService { recorder.respond(to: $0) })
    }

    private func query(_ request: URLRequest?, _ name: String) -> String? {
        guard let url = request?.url else { return nil }

        return URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first { $0.name == name }?
            .value
    }
}
