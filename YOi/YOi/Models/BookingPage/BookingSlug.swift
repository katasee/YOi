enum BookingSlug {
    enum Problem {
        case format
        case unavailable
    }

    private static let lengths = 3...30
    private static let alphanumerics = Set("abcdefghijklmnopqrstuvwxyz0123456789")
    private static let symbols = Set("._-")
    private static let reserved: Set<String> = [
        "api",
        "admin",
        "book",
        "yoi",
        "health",
        "me",
        "account",
        "privacy",
        "support"
    ]

    static func normalized(_ text: String) -> String {
        let allowed = text.lowercased().filter { alphanumerics.contains($0) || symbols.contains($0) }

        return String(allowed.prefix(lengths.upperBound))
    }

    static func problem(in slug: String) -> Problem? {
        guard
            lengths.contains(slug.count),
            slug == normalized(slug),
            let first = slug.first,
            let last = slug.last,
            alphanumerics.contains(first),
            alphanumerics.contains(last)
        else { return .format }

        return reserved.contains(slug) ? .unavailable : nil
    }
}
