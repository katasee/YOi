import Foundation
import Testing
@testable import YOi

struct ImportReviewTests {
    @Test func sameBookingFromTwoSourcesBecomesOne() {
        let written = makeEntry("Катя", price: 120, source: .text)
        let event = makeEntry(" катя", service: "Стрижка", price: 90, source: .calendar(eventId: "1"))
        var review = ImportReview(entries: [written])

        review.add([event])

        var expected = written
        expected.service = "Стрижка"
        expected.source = .calendar(eventId: "1")
        #expect(review.entries == [expected])
    }

    @Test func aCalendarSourceIsKeptWhenTheNotesComeLater() {
        let event = makeEntry("Катя", source: .calendar(eventId: "1"))

        let review = ImportReview(entries: [event, makeEntry("Катя", source: .photo)])

        #expect(review.entries.map(\.source) == [.calendar(eventId: "1")])
    }

    @Test func anUntickedEventFoundInTheNotesIsABooking() {
        let event = makeEntry("Катя", source: .calendar(eventId: "1"), isIncluded: false)

        let review = ImportReview(entries: [event, makeEntry("Катя")])

        #expect(review.entries.map(\.isIncluded) == [true])
    }

    @Test func aLineCrossedOutInOneSourceIsStillDoubtful() {
        let event = makeEntry("Катя", source: .calendar(eventId: "1"))

        let review = ImportReview(entries: [event, makeEntry("Катя", doubts: [.crossedOut])])

        #expect(review.entries.map(\.doubts) == [[.crossedOut]])
    }

    @Test func sameTimeWithOtherNameStaysTwo() {
        let review = ImportReview(entries: [makeEntry("Катя"), makeEntry("Оля")])

        #expect(review.entries.map(\.name) == ["Катя", "Оля"])
    }

    @Test func entriesWithoutATimeAreNeverMerged() {
        let review = ImportReview(entries: [makeEntry("Катя", time: nil), makeEntry("Катя", time: nil)])

        #expect(review.entries.count == 2)
    }

    @Test func aNameKeyIgnoresCaseAndSpaces() {
        #expect(ImportReview.key(forName: "  Катя \n КОВАЛЬ ") == "катя коваль")
    }

    private func makeEntry(
        _ name: String?,
        date: String? = "2027-01-08",
        time: String? = "10:00",
        service: String? = nil,
        price: Int? = nil,
        source: ImportSource = .photo,
        doubts: Set<ImportDoubt> = [],
        isIncluded: Bool = true
    ) -> ImportedEntry {
        ImportedEntry(
            id: UUID(),
            date: date,
            time: time,
            name: name,
            service: service,
            price: price,
            source: source,
            doubts: doubts,
            isIncluded: isIncluded
        )
    }
}
