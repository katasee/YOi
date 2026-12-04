import Testing
@testable import YOi

struct PhoneFormatTests {
    @Test(arguments: [
        ("+48 600 123 456", PhoneCountry.poland, "600123456"),
        ("+380 50 123 45 67", .ukraine, "501234567"),
        ("050 123 45 67", .ukraine, "501234567"),
        ("6001234567", .poland, "600123456"),
        ("600-12", .poland, "60012"),
    ])
    func national(input: String, country: PhoneCountry, expected: String) {
        #expect(PhoneFormat.national(from: input, country: country) == expected)
    }

    @Test func storedNeedsAllDigits() {
        #expect(PhoneFormat.stored(national: "60012345", country: .poland) == nil)
        #expect(PhoneFormat.stored(national: "600123456", country: .poland) == "+48600123456")
    }

    @Test func grouped() {
        #expect(PhoneFormat.grouped("501234567", country: .ukraine) == "50 123 45 67")
        #expect(PhoneFormat.grouped("600123", country: .poland) == "600 123")
    }

    @Test func parsedReadsCountryFromPrefix() {
        let phone = PhoneFormat.parsed("+380501234567")

        #expect(phone?.country == .ukraine)
        #expect(phone?.national == "501234567")
    }

    @Test(arguments: ["+48abc456789", nil])
    func parsedRejects(stored: String?) {
        #expect(PhoneFormat.parsed(stored) == nil)
    }

    @Test(arguments: [
        ("+48600123456", "+48 600 123 456"),
        ("+380501234567", "+380 50 123 45 67"),
        ("@olya", "@olya"),
        ("+4860012", "+4860012"),
    ])
    func display(stored: String, expected: String) {
        #expect(PhoneFormat.display(stored) == expected)
    }

    @Test func displayOfNothing() {
        #expect(PhoneFormat.display(nil) == nil)
    }
}
