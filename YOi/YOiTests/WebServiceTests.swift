import Foundation
import Testing
@testable import YOi

private struct Item: Decodable, Equatable {
    let id: String
}

struct WebServiceTests {
    private let url = URL(string: "https://example.com/items")!

    @Test func getSendsQueryBearerAndTimeout() async throws {
        let recorder = RecordingFetch([(200, #"{"id":"a"}"#)])
        let resource = Resource<Item>(
            url: url,
            method: .get([URLQueryItem(name: "page", value: "2")]),
            token: "token",
            timeout: 30
        )

        let item = try await service(recorder).call(resource)
        let request = recorder.requests.first

        #expect(item == Item(id: "a"))
        #expect(request?.httpMethod == "GET")
        #expect(request?.url?.absoluteString == "https://example.com/items?page=2")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(request?.timeoutInterval == 30)
    }

    @Test func noTokenSendsNoAuthorization() async throws {
        let recorder = RecordingFetch([(200, #"{"id":"a"}"#)])

        _ = try await service(recorder).call(Resource<Item>(url: url))

        #expect(recorder.requests.first?.value(forHTTPHeaderField: "Authorization") == nil)
    }

    @Test func deleteAcceptsAnEmptyNoContent() async throws {
        let recorder = RecordingFetch([(204, "")])

        try await service(recorder).call(Resource<Void>(url: url, method: .delete))

        #expect(recorder.requests.first?.httpMethod == "DELETE")
    }

    @Test func putSendsTheBodyAsJSON() async throws {
        let recorder = RecordingFetch([(200, #"{"id":"a"}"#)])
        let body = Data(#"{"name":"Anna"}"#.utf8)

        _ = try await service(recorder).call(Resource<Item>(url: url, method: .put(body)))
        let request = recorder.requests.first

        #expect(request?.httpMethod == "PUT")
        #expect(request?.httpBody == body)
        #expect(request?.value(forHTTPHeaderField: "Content-Type") == "application/json")
    }

    @Test func nonSuccessKeepsTheBody() async {
        let recorder = RecordingFetch([(400, #"{"code":"invalid"}"#)])

        await #expect(throws: HTTPError.status(400, body: Data(#"{"code":"invalid"}"#.utf8))) {
            try await service(recorder).call(Resource<Item>(url: url))
        }
    }

    @Test(arguments: [401, 404, 500, 503])
    func nonSuccessThrowsItsStatus(status: Int) async {
        let recorder = RecordingFetch([(status, "")])

        await #expect(throws: HTTPError.status(status)) {
            try await service(recorder).call(Resource<Void>(url: url, method: .delete))
        }
    }

    @Test func undecodableBodyThrowsDecodingError() async {
        let recorder = RecordingFetch([(200, "{}")])

        await #expect(throws: DecodingError.self) {
            try await service(recorder).call(Resource<Item>(url: url))
        }
    }

    private func service(_ recorder: RecordingFetch) -> WebService {
        WebService { recorder.respond(to: $0) }
    }
}
