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

    @Test func twoBookingsAtOneTimeAreAsked() {
        let first = makeEntry("Катя")
        var second = makeEntry("Оля")
        var review = ImportReview(entries: [first, second])

        #expect(review.questions == [.sameTime([first, second])])

        second.service = "Стрижка"
        review.save(second)

        #expect(review.questions == [.sameTime([first, second])])

        second.time = "12:00"
        review.save(second)

        #expect(review.questions.isEmpty)
    }

    @Test func repeatedNamesAreOneQuestion() {
        let review = makeReview(["Катя", "Оля", "катя", "Катя ", "Оля", "Ніна"])

        #expect(review.questions == [
            .repeatedNames([
                RepeatedName(id: "катя", name: "Катя", count: 3),
                RepeatedName(id: "оля", name: "Оля", count: 2)
            ])
        ])
    }

    @Test func confirmedNamesAreNotAskedAgain() {
        var review = makeReview(["Катя", "Катя", "Оля", "Оля"])

        review.answerNames(onePerson: ["катя", "оля"])

        #expect(review.questions.isEmpty)
    }

    @Test func renamingOneOfThreeIsEnough() {
        var review = makeReview(["Катя", "Катя", "Катя"])

        review.answerNames(onePerson: [])

        #expect(review.questions == [.tellApart(review.entries)])

        var renamed = review.entries[0]
        renamed.name = "КАТЯ"
        review.save(renamed)

        #expect(review.questions == [.tellApart(review.entries)])

        renamed.name = "Катя Коваль"
        review.save(renamed)

        #expect(review.questions.isEmpty)
    }

    @Test func aNewRepeatIsAskedAfterTheAnswer() {
        var review = makeReview(["Оля", "Оля", "Ніна"])
        review.answerNames(onePerson: [])

        var renamed = review.entries[0]
        renamed.name = "Ніна"
        review.save(renamed)

        #expect(review.questions == [.repeatedNames([RepeatedName(id: "ніна", name: "Ніна", count: 2)])])
    }

    @Test func aNameLeftWithOneBookingIsNotAsked() {
        var review = makeReview(["Катя", "Катя"])

        review.delete(review.entries[0].id)

        #expect(review.questions.isEmpty)
    }

    @Test func untickedEventsAskNothing() {
        let event = makeEntry("Стоматолог", time: nil, isIncluded: false)
        var review = ImportReview(entries: [event])

        #expect(review.questions.isEmpty)

        review.toggleIncluded(event.id)

        #expect(review.questions.map(\.id) == ["missingTime \(event.id)"])
    }

    @Test func doubtfulHourDoesNotBlock() {
        let review = ImportReview(entries: [makeEntry("Катя", time: "15:00", doubts: [.time])])

        #expect(review.questions.isEmpty)
    }

    @Test func questionsComeInTheirOrder() {
        let nameless = makeEntry("  ", date: "2027-01-09")
        let timeless = makeEntry("Іра", time: nil)
        let dateless = makeEntry("Марта", date: nil)
        let crossedOut = makeEntry("Ліза", date: "2027-01-10", doubts: [.crossedOut])
        let clash = [makeEntry("Катя"), makeEntry("Оля")]
        let repeated = makeEntry("Оля", time: "18:00")

        let review = ImportReview(entries: [repeated] + clash + [nameless, timeless, dateless, crossedOut])

        #expect(review.questions == [
            .crossedOut(crossedOut),
            .missingDate(dateless),
            .missingTime(timeless),
            .missingName(nameless),
            .sameTime(clash),
            .repeatedNames([RepeatedName(id: "оля", name: "Оля", count: 2)])
        ])
    }

    @Test func keepingACrossedOutLineLeavesItsUnreadTimeOpen() {
        let entry = makeEntry("Катя", time: nil, doubts: [.crossedOut, .time])
        var review = ImportReview(entries: [entry])

        review.keepCrossedOut(entry.id)

        #expect(review.questions == [.missingTime(review.entries[0])])

        review.chooseTime("18:00", for: entry.id)

        #expect(review.questions.isEmpty)
        #expect(review.entries.map(\.time) == ["18:00"])
        #expect(review.entries.map(\.doubts) == [[]])
    }

    @Test func onlyTheUntickedNameIsToldApart() {
        var review = makeReview(["Катя", "Катя", "Оля", "Оля"])

        review.answerNames(onePerson: ["оля"])

        #expect(review.questions == [.tellApart(Array(review.entries.prefix(2)))])
    }

    @Test func aNameRepeatedAgainAfterARenameIsAskedAgain() {
        var review = makeReview(["Катя", "Катя"])
        review.answerNames(onePerson: [])
        var renamed = review.entries[0]
        renamed.name = "Катя Коваль"
        review.save(renamed)

        review.save(makeEntry("Катя", time: "18:00"))

        #expect(review.questions == [.repeatedNames([RepeatedName(id: "катя", name: "Катя", count: 2)])])
    }

    @Test func aNameRepeatedAgainAfterADeletionIsAskedAgain() {
        var review = makeReview(["Катя", "Катя"])
        review.answerNames(onePerson: [])
        review.delete(review.entries[0].id)

        review.save(makeEntry("Катя", time: "18:00"))

        #expect(review.questions == [.repeatedNames([RepeatedName(id: "катя", name: "Катя", count: 2)])])
    }

    @Test func aChosenTimeThatMatchesAnEventMakesOneBooking() {
        let event = makeEntry("Катя", source: .calendar(eventId: "1"))
        let written = makeEntry("Катя", time: nil, price: 120)
        var review = ImportReview(entries: [event, written])

        review.chooseTime("10:00", for: written.id)

        #expect(review.entries.map(\.price) == [120])
        #expect(review.entries.map(\.source) == [.calendar(eventId: "1")])
        #expect(review.questions.isEmpty)
    }

    @Test func anEditThatMatchesAnEventMakesOneBooking() {
        let event = makeEntry("Катя", source: .calendar(eventId: "1"))
        var written = makeEntry("Катя", time: nil, price: 120)
        var review = ImportReview(entries: [event, written])

        written.time = "10:00"
        review.save(written)

        #expect(review.entries.map(\.price) == [120])
        #expect(review.entries.map(\.source) == [.calendar(eventId: "1")])
    }

    @Test func differentPeopleAtOneTimeAreNotMerged() {
        var review = makeReview(["Катя", "Катя"])
        review.answerNames(onePerson: [])

        var moved = review.entries[1]
        moved.time = review.entries[0].time
        review.save(moved)

        #expect(review.questions == [.sameTime(review.entries), .tellApart(review.entries)])
        #expect(review.entries.count == 2)
    }

    @Test func aPriceOfAnotherServiceIsNotTaken() {
        let haircut = makeEntry("Катя", service: "Стрижка")
        let colouring = makeEntry("Катя", service: "Фарбування", price: 900)

        let review = ImportReview(entries: [haircut, colouring])

        #expect(review.entries == [haircut])
    }

    @Test func aTimeSheChoseIsNotDoubtfulAfterMerging() {
        let doubtful = makeEntry("Катя", doubts: [.time])
        let unread = makeEntry("Катя", time: nil)
        var review = ImportReview(entries: [doubtful, unread])

        review.chooseTime("10:00", for: unread.id)

        #expect(review.entries.map(\.doubts) == [[]])
    }

    @Test func aConfirmedNameIsForgottenWithItsRepeat() {
        var review = makeReview(["Катя", "Катя"])
        review.answerNames(onePerson: ["катя"])
        review.delete(review.entries[0].id)

        review.save(makeEntry("Катя", time: "18:00"))

        #expect(review.questions == [.repeatedNames([RepeatedName(id: "катя", name: "Катя", count: 2)])])
    }

    private func makeReview(_ names: [String]) -> ImportReview {
        ImportReview(
            entries: names.enumerated().map { index, name in
                makeEntry(name, time: "\(10 + index):00")
            }
        )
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
