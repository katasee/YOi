import Foundation

struct ImportReview: Codable, Equatable {
    private(set) var entries: [ImportedEntry] = []

    private var confirmedNames: Set<String> = []
    private var differentNames: Set<String> = []

    init(entries: [ImportedEntry] = []) {
        add(entries)
    }

    static func key(forName name: String) -> String {
        name.split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .lowercased()
    }

    var questions: [ImportQuestion] {
        let included = entries.filter(\.isIncluded)
        var questions: [ImportQuestion] = []

        questions += included.filter { $0.doubts.contains(.crossedOut) }.map { .crossedOut($0) }
        questions += included.filter { $0.date == nil }.map { .missingDate($0) }
        questions += included.filter { $0.time == nil }.map { .missingTime($0) }
        questions += included.filter { $0.nameKey == nil }.map { .missingName($0) }
        questions += included.repeated(by: \.moment).map { .sameTime($0) }

        let names = unansweredNames
        if names.isEmpty == false {
            questions.append(.repeatedNames(names))
        }

        questions += included
            .repeated(by: \.nameKey)
            .filter { $0[0].nameKey.map(differentNames.contains) == true }
            .map { .tellApart($0) }

        return questions
    }

    private var unansweredNames: [RepeatedName] {
        entries
            .filter(\.isIncluded)
            .repeated(by: \.nameKey)
            .compactMap { group in
                guard
                    let name = group[0].name,
                    let key = group[0].nameKey,
                    confirmedNames.contains(key) == false,
                    differentNames.contains(key) == false
                else { return nil }

                return RepeatedName(
                    id: key,
                    name: name,
                    count: group.count
                )
            }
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
            settleName(of: entries[index], renamedTo: entry)
            entries[index] = entry
        } else {
            entries.append(entry)
        }

        absorbDuplicates(of: entry.id)
        forgetAnswersForSingleNames()
    }

    mutating func delete(_ id: UUID) {
        entries.removeAll { $0.id == id }
        forgetAnswersForSingleNames()
    }

    mutating func toggleIncluded(_ id: UUID) {
        update(id) { $0.isIncluded.toggle() }
        forgetAnswersForSingleNames()
    }

    mutating func chooseTime(_ time: String, for id: UUID) {
        update(id) {
            $0.time = time
            $0.timeChoices = []
            $0.doubts.remove(.time)
        }
        absorbDuplicates(of: id)
        forgetAnswersForSingleNames()
    }

    mutating func keepCrossedOut(_ id: UUID) {
        update(id) { $0.doubts.remove(.crossedOut) }
    }

    mutating func answerNames(onePerson: Set<RepeatedName.ID>) {
        let asked = Set(unansweredNames.map(\.id))
        confirmedNames.formUnion(asked.intersection(onePerson))
        differentNames.formUnion(asked.subtracting(onePerson))
    }

    private mutating func settleName(of old: ImportedEntry, renamedTo new: ImportedEntry) {
        guard
            old.isIncluded,
            let key = old.nameKey,
            key != new.nameKey,
            differentNames.remove(key) != nil
        else { return }

        confirmedNames.insert(key)
    }

    private mutating func absorbDuplicates(of id: UUID) {
        guard
            let entry = entries.first(where: { $0.id == id }),
            let key = entry.nameKey,
            differentNames.contains(key) == false
        else { return }

        let duplicates = entries.filter { $0.id != id && $0.isSameBooking(as: entry) }

        for duplicate in duplicates {
            entries.removeAll { $0.id == duplicate.id }
            update(id) {
                $0.absorb(duplicate)
                $0.doubts.remove(.time)
            }
        }
    }

    private mutating func forgetAnswersForSingleNames() {
        let repeated = Set(entries.filter(\.isIncluded).repeated(by: \.nameKey).compactMap { $0[0].nameKey })
        confirmedNames.formIntersection(repeated)
        differentNames.formIntersection(repeated)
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

    var moment: String? {
        guard let date, let time else { return nil }

        return "\(date) \(time)"
    }

    func isSameBooking(as other: ImportedEntry) -> Bool {
        guard let moment, let nameKey else { return false }

        return moment == other.moment && nameKey == other.nameKey
    }

    func hasSameService(as other: ImportedEntry) -> Bool {
        guard let service, let otherService = other.service else { return true }

        return ImportReview.key(forName: service) == ImportReview.key(forName: otherService)
    }

    mutating func absorb(_ other: ImportedEntry) {
        if hasSameService(as: other) {
            price = price ?? other.price
        }
        service = service ?? other.service
        doubts.formUnion(other.doubts)
        isIncluded = isIncluded || other.isIncluded

        if case .calendar = source { return }
        if case .calendar = other.source {
            source = other.source
        }
    }
}

private extension [ImportedEntry] {
    func repeated(by key: (ImportedEntry) -> String?) -> [[ImportedEntry]] {
        var groups: [String: [ImportedEntry]] = [:]
        var order: [String] = []

        for entry in self {
            guard let key = key(entry) else { continue }

            if groups[key] == nil {
                order.append(key)
            }
            groups[key, default: []].append(entry)
        }

        return order.compactMap { groups[$0] }.filter { $0.count > 1 }
    }
}
