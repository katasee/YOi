import Foundation
import Synchronization
import Testing
@testable import YOi

private final class RecordingFetch: Sendable {
    private struct State {
        var responses: [(status: Int, body: String)]
        var requests: [URLRequest] = []
    }

    private let state: Mutex<State>

    init(_ responses: [(status: Int, body: String)]) {
        state = Mutex(State(responses: responses))
    }

    var requests: [URLRequest] {
        state.withLock { $0.requests }
    }

    func respond(to request: URLRequest) -> (Data, URLResponse) {
        let response = state.withLock { state in
            state.requests.append(request)
            return state.responses.removeFirst()
        }
        let http = HTTPURLResponse(
            url: request.url!,
            statusCode: response.status,
            httpVersion: nil,
            headerFields: nil
        )!

        return (Data(response.body.utf8), http)
    }
}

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

    @Test func unauthorizedIsExpired() async {
        let lists = RecordingFetch([(401, #"{"error":{"code":401}}"#)])
        let events = RecordingFetch([(401, #"{"error":{"code":401}}"#)])

        await #expect(throws: GoogleCalendarError.expired) {
            try await api(lists).calendarList(accessToken: "token")
        }
        await #expect(throws: GoogleCalendarError.expired) {
            try await self.events(api(events))
        }
    }

    @Test func serverErrorIsUnavailable() async {
        let lists = RecordingFetch([(500, "")])
        let events = RecordingFetch([(500, "")])

        await #expect(throws: GoogleCalendarError.unavailable) {
            try await api(lists).calendarList(accessToken: "token")
        }
        await #expect(throws: GoogleCalendarError.unavailable) {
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
        GoogleCalendarAPI(fetch: { recorder.respond(to: $0) })
    }

    private func query(_ request: URLRequest?, _ name: String) -> String? {
        guard let url = request?.url else { return nil }

        return URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first { $0.name == name }?
            .value
    }
}
