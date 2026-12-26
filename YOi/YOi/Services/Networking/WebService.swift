import Foundation

enum HTTPError: Error, Equatable {
    case invalidResponse
    case status(Int, body: Data = Data())
}

struct WebService: Sendable {
    typealias Fetch = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private let fetch: Fetch

    init(fetch: @escaping Fetch = { try await URLSession.shared.data(for: $0) }) {
        self.fetch = fetch
    }

    func call<Response>(_ resource: Resource<Response>) async throws -> Response {
        let (data, response) = try await fetch(resource.request)

        guard let status = (response as? HTTPURLResponse)?.statusCode else { throw HTTPError.invalidResponse }
        guard (200..<300).contains(status) else { throw HTTPError.status(status, body: data) }

        return try resource.decode(data)
    }
}
