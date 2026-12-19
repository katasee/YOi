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

    @Test func unauthorizedThrowsUnauthorized() async {
        let recorder = RecordingFetch([(401, "")])

        await #expect(throws: YOiAPIError.unauthorized) {
            try await api(recorder).deleteAccount(idToken: "token")
        }
    }

    @Test(arguments: [404, 500, 503])
    func otherStatusThrowsUnavailable(status: Int) async {
        let recorder = RecordingFetch([(status, "")])

        await #expect(throws: YOiAPIError.unavailable) {
            try await api(recorder).deleteAccount(idToken: "token")
        }
    }

    private func api(_ recorder: RecordingFetch) -> YOiAPI {
        YOiAPI(webService: WebService { recorder.respond(to: $0) })
    }
}
