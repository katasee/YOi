import Foundation

struct EntryForm {
    private static let maxPriceDigits = 6
    private static let fullTimeDigits = 4
    private static let shortTimeDigits = 3
    private static let lastTensOfHours: Character = "2"
    private static let minuteDigits = 2

    var date: String?
    var time: String
    var name: String
    var service: String
    var price: String

    init(_ entry: ImportedEntry) {
        date = entry.date
        time = entry.time ?? ""
        name = entry.name ?? ""
        service = entry.service ?? ""
        price = entry.price.map { String($0) } ?? ""
    }

    func applied(to entry: ImportedEntry) -> ImportedEntry? {
        guard
            let date,
            let time = storageTime,
            let name = Self.filled(name)
        else { return nil }

        var saved = entry
        saved.date = date
        saved.time = time
        saved.name = name
        saved.service = Self.filled(service)
        saved.price = Int(price)
        saved.doubts = []
        saved.timeChoices = []
        saved.isIncluded = true
        return saved
    }

    static func maskedTime(_ text: String) -> String {
        let typed = digits(in: text)
        let length = typed.first.map { $0 > lastTensOfHours } == true ? shortTimeDigits : fullTimeDigits
        let digits = typed.prefix(length)

        guard digits.count == length else { return String(digits) }

        return "\(digits.dropLast(minuteDigits)):\(digits.suffix(minuteDigits))"
    }

    static func maskedPrice(_ text: String) -> String {
        String(digits(in: text).prefix(maxPriceDigits))
    }

    private var storageTime: String? {
        let parts = time.split(separator: ":", omittingEmptySubsequences: false)

        guard
            parts.count == 2,
            parts[1].count == Self.minuteDigits,
            let hour = Int(parts[0]), (0..<24).contains(hour),
            let minute = Int(parts[1]), (0..<60).contains(minute)
        else { return nil }

        return DateFormat.storageTime(minutesOfDay: hour * 60 + minute)
    }

    private static func filled(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func digits(in text: String) -> String {
        text.filter { $0.isASCII && $0.isNumber }
    }
}
