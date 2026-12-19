import Foundation
import Synchronization

final class RecordingFetch: Sendable {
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
