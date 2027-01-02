import Testing
@testable import YOi

struct ImportedServiceTests {
    @Test(arguments: [
        ("120 zł", "120"),
        ("", ""),
        ("99999999999999999999", "999999")
    ])
    func priceKeepsDigitsOnly(text: String, digits: String) {
        #expect(ImportedService.priceDigits(in: text) == digits)
    }
}
