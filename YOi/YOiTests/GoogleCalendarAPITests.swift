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

    @Test func errorStatusThrowsUnavailable() async {
        let recorder = RecordingFetch([(401, #"{"error":{"code":401}}"#)])

        await #expect(throws: GoogleCalendarError.unavailable) {
            try await api(recorder).calendarList(accessToken: "token")
        }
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
