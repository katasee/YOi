import Foundation
import Testing
@testable import YOi

struct CurrencyTests {
    @Test(arguments: [
        ("uk_PL", Currency.pln),
        ("uk_UA", Currency.uah),
        ("de_DE", Currency.eur),
        ("en_US", Currency.usd),
        ("en_GB", Currency.usd)
    ])
    func followsTheRegionAndFallsBackToDollars(identifier: String, expected: Currency) {
        #expect(Currency.regional(Locale(identifier: identifier)) == expected)
    }
}
