import Foundation

struct ImportedService: Identifiable, Codable, Equatable {
    private static let maxPriceDigits = 6

    let id: UUID
    var name: String
    var price: Int?
    var emoji: String?
    var isKept: Bool
    let isAdded: Bool

    init(
        id: UUID = UUID(),
        name: String,
        price: Int? = nil,
        emoji: String? = nil,
        isKept: Bool = true,
        isAdded: Bool = false
    ) {
        self.id = id
        self.name = name
        self.price = price
        self.emoji = emoji
        self.isKept = isKept
        self.isAdded = isAdded
    }

    var isBlank: Bool {
        hasName == false && price == nil
    }

    var isReady: Bool {
        isKept == false || isBlank || (hasName && (price ?? 0) > 0)
    }

    private var hasName: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    static func priceDigits(in text: String) -> String {
        let digits = text.compactMap(\.wholeNumberValue).filter { (0...9).contains($0) }

        return digits.prefix(maxPriceDigits).map(String.init).joined()
    }
}
