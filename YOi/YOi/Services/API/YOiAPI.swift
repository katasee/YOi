import Foundation

enum YOiAPIError: Error {
    case unauthorized
    case unavailable
}

struct YOiAPI: Sendable {
    typealias Fetch = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private static let baseURL = URL(string: "https://api.getyoi.app")!
    private static let timeout: TimeInterval = 30

    private let fetch: Fetch

    init(fetch: @escaping Fetch = { try await URLSession.shared.data(for: $0) }) {
        self.fetch = fetch
    }

    func deleteAccount(idToken: String) async throws {
        var request = URLRequest(url: Self.baseURL.appending(path: "account"), timeoutInterval: Self.timeout)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        let (_, response) = try await fetch(request)

        switch (response as? HTTPURLResponse)?.statusCode {
        case .some(200..<300):
            return
        case .some(401):
            throw YOiAPIError.unauthorized
        default:
            throw YOiAPIError.unavailable
        }
    }
}
