import Foundation
import Testing
@testable import YOi

struct ServerDeviceRepositoryTests {
    @Test(arguments: [
        ("uk", "uk"),
        ("pl", "pl"),
        ("en", "en"),
        ("de", "en"),
        (nil, "en")
    ])
    func sendsASupportedLanguage(language: String?, sent: String) async throws {
        let recorder = RecordingFetch([(204, "")])

        try await repository(language: language) { recorder.respond(to: $0) }.save(token: "0aff")
        let body = try #require(recorder.requests.first?.httpBody)

        #expect(try JSONDecoder().decode(DeviceDocument.self, from: body).language == sent)
    }

    @Test func offlineIsNetwork() async {
        let repository = repository { _ in throw URLError(.notConnectedToInternet) }

        await #expect(throws: DeviceError.network) { try await repository.save(token: "0aff") }
        await #expect(throws: DeviceError.network) { try await repository.remove(token: "0aff") }
    }

    @Test func aRefusalIsGeneric() async {
        let recorder = RecordingFetch([(503, ""), (401, "")])
        let repository = repository { recorder.respond(to: $0) }

        await #expect(throws: DeviceError.generic) { try await repository.save(token: "0aff") }
        await #expect(throws: DeviceError.generic) { try await repository.remove(token: "0aff") }
    }

    private func repository(
        language: String? = "uk",
        fetch: @escaping WebService.Fetch
    ) -> ServerDeviceRepository {
        ServerDeviceRepository(
            accountRepository: FakeAccountRepository(password: "p"),
            api: YOiAPI(webService: WebService(fetch: fetch)),
            environment: .sandbox,
            language: { language }
        )
    }
}
