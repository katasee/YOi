import Foundation

struct ImportReview: Codable, Equatable {
    private(set) var entries: [ImportedEntry] = []

    init(entries: [ImportedEntry] = []) {
        add(entries)
    }

    static func key(forName name: String) -> String {
        name.split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .lowercased()
    }

    mutating func add(_ new: [ImportedEntry]) {
        for entry in new {
            if let index = entries.firstIndex(where: { $0.isSameBooking(as: entry) }) {
                entries[index].absorb(entry)
            } else {
                entries.append(entry)
            }
        }
    }

    mutating func save(_ entry: ImportedEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
        } else {
            entries.append(entry)
        }
    }

    mutating func delete(_ id: UUID) {
        entries.removeAll { $0.id == id }
    }

    mutating func toggleIncluded(_ id: UUID) {
        update(id) { $0.isIncluded.toggle() }
    }

    private mutating func update(_ id: UUID, _ change: (inout ImportedEntry) -> Void) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }

        change(&entries[index])
    }
}

private extension ImportedEntry {
    var nameKey: String? {
        guard let name else { return nil }

        let key = ImportReview.key(forName: name)
        return key.isEmpty ? nil : key
    }

    func isSameBooking(as other: ImportedEntry) -> Bool {
        guard let date, let time, let nameKey else { return false }

        return date == other.date && time == other.time && nameKey == other.nameKey
    }

    mutating func absorb(_ other: ImportedEntry) {
        service = service ?? other.service
        price = price ?? other.price
        doubts.formUnion(other.doubts)
        isIncluded = isIncluded || other.isIncluded

        if case .calendar = source { return }
        if case .calendar = other.source {
            source = other.source
        }
    }
}
