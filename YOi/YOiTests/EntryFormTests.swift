import Foundation
import Testing
@testable import YOi

struct EntryFormTests {
    @Test func chosenTimeIsStoredWithTwoDigits() {
        #expect(saved { $0.time = ClockTime(minutesOfDay: 9 * 60 + 5) }?.time == "09:05")
    }

    @Test func readTimeIsShownOnTheWheel() {
        #expect(EntryForm(makeEntry()).time == ClockTime(minutesOfDay: 15 * 60))
    }

    @Test func formRefusesAMissingTime() {
        #expect(saved { $0.time = nil } == nil)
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

    @Test func theReadPriceSurvivesAnEdit() {
        #expect(saved { $0.service = "Укладка" }?.price == 120)
    }

    @Test func aBlankServiceStaysUnknown() {
        let entry = saved { $0.service = " " }

        #expect(entry != nil)
        #expect(entry?.service == nil)
    }

    @Test func anEditedPersonalEventIsIncluded() {
        #expect(saved { _ in }?.isIncluded == true)
    }

    private func saved(_ change: (inout EntryForm) -> Void) -> ImportedEntry? {
        let entry = makeEntry()
        var form = EntryForm(entry)
        change(&form)
        return form.applied(to: entry)
    }

    private func makeEntry() -> ImportedEntry {
        ImportedEntry(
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
    }
}
