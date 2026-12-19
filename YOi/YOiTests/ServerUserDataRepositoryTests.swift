import Foundation
import Testing
@testable import YOi

struct ServerUserDataRepositoryTests {
    @Test func deletesWithFreshToken() async throws {
        let recorder = RecordingFetch([(204, "")])

        try await repository(recorder).deleteAllData()

        #expect(recorder.requests.count == 1)
        #expect(recorder.requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    @Test func unauthorizedAsksToSignInAgain() async {
        let recorder = RecordingFetch([(401, "")])

        await #expect(throws: AccountError.requiresRecentLogin) {
            try await repository(recorder).deleteAllData()
        }
    }

    @Test func serverFailureIsGeneric() async {
        let recorder = RecordingFetch([(503, "")])

        await #expect(throws: AccountError.generic) {
            try await repository(recorder).deleteAllData()
        }
    }

    @Test func offlineIsNetwork() async {
        let repository = ServerUserDataRepository(
            accountRepository: FakeAccountRepository(password: "p"),
            api: YOiAPI(webService: WebService { _ in throw URLError(.notConnectedToInternet) })
        )

        await #expect(throws: AccountError.network) {
            try await repository.deleteAllData()
        }
    }

    @Test func noTokenSendsNothing() async {
        let recorder = RecordingFetch([(204, "")])
        let repository = ServerUserDataRepository(
            accountRepository: FailingAccountRepository(error: .requiresRecentLogin),
            api: YOiAPI(webService: WebService { recorder.respond(to: $0) })
        )

        await #expect(throws: AccountError.requiresRecentLogin) {
            try await repository.deleteAllData()
        }
        #expect(recorder.requests.isEmpty)
    }

    private func repository(_ recorder: RecordingFetch) -> ServerUserDataRepository {
        ServerUserDataRepository(
            accountRepository: FakeAccountRepository(password: "p"),
            api: YOiAPI(webService: WebService { recorder.respond(to: $0) })
        )
    }
}
