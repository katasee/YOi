import Foundation

struct YOiAPI: Sendable {
    private static let baseURL = URL(string: "https://api.getyoi.app")!
    private static let timeout: TimeInterval = 30

    private let webService: WebService

    init(webService: WebService = WebService()) {
        self.webService = webService
    }

    func deleteAccount(idToken: String) async throws {
        let resource = Resource<Void>(
            url: Self.baseURL.appending(path: "account"),
            method: .delete,
            token: idToken,
            timeout: Self.timeout
        )

        try await webService.call(resource)
    }
}
