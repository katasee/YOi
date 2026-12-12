import Foundation

extension Client {
    var handle: ClientHandle? {
        if let instagram, instagram.isEmpty == false {
            ClientHandle(network: .instagram, value: instagram)
        } else if let telegram, telegram.isEmpty == false {
            ClientHandle(network: .telegram, value: telegram)
        } else {
            nil
        }
    }

    static func normalizedHandle(_ text: String, network: ClientNetwork) -> String {
        let handle = profileHandle(in: text, hosts: network.profileHosts) ?? text
        let allowed = handle.lowercased().filter { network.handleCharacters.contains($0) }

        return String(allowed.prefix(network.handleMaxLength))
    }

    private static func profileHandle(in text: String, hosts: [String]) -> String? {
        let lowered = text.lowercased()

        guard let range = hosts.lazy.compactMap({ lowered.firstRange(of: $0) }).first else { return nil }

        let path = lowered[range.upperBound...].split { $0 == "/" || $0 == "?" }

        return path.first.map(String.init) ?? ""
    }
}

private extension ClientNetwork {
    var profileHosts: [String] {
        switch self {
        case .instagram: ["instagram.com/"]
        case .telegram: ["telegram.me/", "t.me/"]
        }
    }

    var handleCharacters: Set<Character> {
        switch self {
        case .instagram: Set("abcdefghijklmnopqrstuvwxyz0123456789._")
        case .telegram: Set("abcdefghijklmnopqrstuvwxyz0123456789_")
        }
    }

    var handleMaxLength: Int {
        switch self {
        case .instagram: 30
        case .telegram: 32
        }
    }
}

extension Sequence where Element == Client {
    var takenHandles: Set<String> {
        Set(compactMap { $0.instagram.map { Client.normalizedHandle($0, network: .instagram) } })
    }
}
