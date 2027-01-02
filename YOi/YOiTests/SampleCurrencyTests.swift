import Foundation
import Testing
@testable import YOi

struct SampleCurrencyTests {
    @Test(arguments: [
        ("uk_PL", Currency.pln),
        ("uk_UA", Currency.uah),
        ("de_DE", Currency.eur),
        ("en_US", Currency.usd),
        ("en_GB", Currency.usd)
    ])
    func followsTheRegionAndFallsBackToDollars(identifier: String, expected: Currency) {
        #expect(Currency.sample(for: Locale(identifier: identifier)) == expected)
    }
}
