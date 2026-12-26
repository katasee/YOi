import Foundation

enum HTTPMethod {
    case get([URLQueryItem])
    case put(Data)
    case delete

    var name: String {
        switch self {
        case .get: "GET"
        case .put: "PUT"
        case .delete: "DELETE"
        }
    }
}

struct Resource<Response> {
    let url: URL
    let method: HTTPMethod
    let token: String?
    let timeout: TimeInterval
    let decode: (Data) throws -> Response

    var request: URLRequest {
        var request = URLRequest(url: requestURL, timeoutInterval: timeout)
        request.httpMethod = method.name
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if case .put(let body) = method {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }

    private var requestURL: URL {
        guard case .get(let query) = method, query.isEmpty == false else { return url }

        return url.appending(queryItems: query)
    }
}

extension Resource where Response: Decodable {
    init(
        url: URL,
        method: HTTPMethod = .get([]),
        token: String? = nil,
        timeout: TimeInterval = 60
    ) {
        self.init(
            url: url,
            method: method,
            token: token,
            timeout: timeout,
            decode: { try JSONDecoder().decode(Response.self, from: $0) }
        )
    }
}

extension Resource where Response == Void {
    init(
        url: URL,
        method: HTTPMethod,
        token: String? = nil,
        timeout: TimeInterval = 60
    ) {
        self.init(
            url: url,
            method: method,
            token: token,
            timeout: timeout,
            decode: { _ in }
        )
    }
}
