import Foundation

final class ServerDeviceRepository: DeviceRepository {
    private static let languages = ["uk", "pl", "en"]
    private static let fallbackLanguage = "en"

    private let accountRepository: AccountRepository
    private let api: YOiAPI
    private let environment: DeviceDocument.Environment
    private let language: () -> String?

    init(
        accountRepository: AccountRepository = FirebaseAccountRepository(),
        api: YOiAPI = YOiAPI(),
        environment: DeviceDocument.Environment = .current,
        language: @escaping () -> String? = { Bundle.main.preferredLocalizations.first }
    ) {
        self.accountRepository = accountRepository
        self.api = api
        self.environment = environment
        self.language = language
    }

    func save(token: String) async throws {
        let document = DeviceDocument(environment: environment, language: supportedLanguage)

        try await call { idToken in
            try await api.saveDevice(
                document,
                token: token,
                idToken: idToken
            )
        }
    }

    func remove(token: String) async throws {
        try await call { idToken in
            try await api.removeDevice(token: token, idToken: idToken)
        }
    }

    private var supportedLanguage: String {
        language().flatMap { Self.languages.contains($0) ? $0 : nil } ?? Self.fallbackLanguage
    }

    private func call(_ request: (String) async throws -> Void) async throws {
        do {
            try await request(try await accountRepository.idToken())
        } catch is URLError {
            throw DeviceError.network
        } catch AccountError.network {
            throw DeviceError.network
        } catch {
            throw DeviceError.generic
        }
    }
}
