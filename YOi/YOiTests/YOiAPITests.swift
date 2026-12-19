import Foundation
import Testing
@testable import YOi

struct YOiAPITests {
    @Test func deleteSendsMethodURLBearerAndTimeout() async throws {
        let recorder = RecordingFetch([(204, "")])

        try await api(recorder).deleteAccount(idToken: "token")
        let request = recorder.requests.first

        #expect(recorder.requests.count == 1)
        #expect(request?.httpMethod == "DELETE")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/account")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(request?.timeoutInterval == 30)
    }

    private func api(_ recorder: RecordingFetch) -> YOiAPI {
        YOiAPI(webService: WebService { recorder.respond(to: $0) })
    }
}
