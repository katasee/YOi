import Foundation
import Testing
@testable import YOi

struct EntryFormTests {
    @Test(arguments: ["25:00", "12:60", "9", "9:3", "150", ":30", ""])
    func formRefusesAnImpossibleTime(time: String) {
        #expect(saved { $0.time = time } == nil)
    }

    @Test func timeIsStoredWithTwoDigits() {
        #expect(saved { $0.time = "9:30" }?.time == "09:30")
    }

    @Test func formRefusesABlankName() {
        #expect(saved { $0.name = "  " } == nil)
    }

    @Test func formRefusesAMissingDay() {
        #expect(saved { $0.date = nil } == nil)
    }

    @Test func savedEntryIsNoLongerInDoubt() {
        let entry = saved { _ in }

        #expect(entry?.doubts == [])
        #expect(entry?.timeChoices == [])
    }

    @Test func emptyPriceStaysUnknown() {
        let entry = saved {
            $0.price = ""
            $0.service = " "
        }

        #expect(entry != nil)
        #expect(entry?.price == nil)
        #expect(entry?.service == nil)
    }

    @Test(arguments: [
        ("93", "93"),
        ("930", "9:30"),
        ("9:305", "9:30"),
        ("150", "150"),
        ("1500", "15:00"),
        ("15:007", "15:00"),
        ("15:0", "150")
    ])
    func colonAppearsOnlyWithTheLastDigit(typed: String, shown: String) {
        #expect(EntryForm.maskedTime(typed) == shown)
    }

    @Test func priceKeepsSixDigitsAtMost() {
        #expect(EntryForm.maskedPrice("120 zł") == "120")
        #expect(EntryForm.maskedPrice(String(repeating: "9", count: 20)) == "999999")
    }

    @Test func anEditedPersonalEventIsIncluded() {
        #expect(saved { _ in }?.isIncluded == true)
    }

    private func saved(_ change: (inout EntryForm) -> Void) -> ImportedEntry? {
        let entry = ImportedEntry(
            id: UUID(),
            date: "2027-01-08",
            time: "15:00",
            name: "Катя",
            service: "Стрижка",
            price: 120,
            source: .photo,
            doubts: [.time],
            timeChoices: ["15:00", "18:00"],
            isIncluded: false
        )
        var form = EntryForm(entry)
        change(&form)
        return form.applied(to: entry)
    }
}
