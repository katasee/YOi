import Foundation

struct EntryForm {
    var date: String?
    var time: ClockTime?
    var name: String
    var service: String

    init(_ entry: ImportedEntry) {
        date = entry.date
        time = entry.time.flatMap(DateFormat.minutesOfDay).map(ClockTime.init)
        name = entry.name ?? ""
        service = entry.service ?? ""
    }

    func applied(to entry: ImportedEntry) -> ImportedEntry? {
        guard
            let date,
            let time,
            let name = Self.filled(name)
        else { return nil }

        var saved = entry
        saved.date = date
        saved.time = DateFormat.storageTime(minutesOfDay: time.minutesOfDay)
        saved.name = name
        saved.service = Self.filled(service)
        saved.doubts = []
        saved.timeChoices = []
        saved.isIncluded = true
        return saved
    }

    private static func filled(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
