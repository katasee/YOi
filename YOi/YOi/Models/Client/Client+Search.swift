import Foundation

extension Client {
    private static let phoneQueryCharacters = Set(" +-()")

    func matches(_ query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmed.isEmpty == false else { return true }

        return nameMatches(trimmed) || handleMatches(trimmed) || phoneMatches(trimmed)
    }

    private func nameMatches(_ query: String) -> Bool {
        name?.localizedStandardContains(query) ?? false
    }

    private func handleMatches(_ query: String) -> Bool {
        guard let handle else { return false }

        let text = query.hasPrefix("@") ? String(query.dropFirst()) : query

        return text.isEmpty || handle.value.localizedStandardContains(text)
    }

    private func phoneMatches(_ query: String) -> Bool {
        guard
            let phone,
            query.allSatisfy({ $0.isNumber || Self.phoneQueryCharacters.contains($0) })
        else { return false }

        let digits = query.filter(\.isNumber)

        return digits.isEmpty == false && phone.filter(\.isNumber).contains(digits)
    }
}

extension Sequence where Element == Client {
    func bestMatches(for query: String, limit: Int) -> [Client] {
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else { return [] }

        return Array(filter { $0.matches(query) }.sortedNewestFirst().prefix(limit))
    }
}
