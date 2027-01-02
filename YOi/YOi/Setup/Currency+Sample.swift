import Foundation

extension Currency {
    static func sample(for locale: Locale) -> Currency {
        locale.currency.flatMap { Currency(rawValue: $0.identifier) } ?? .usd
    }
}
