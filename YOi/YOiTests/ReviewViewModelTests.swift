import Foundation
import Testing
@testable import YOi

@MainActor
struct ReviewViewModelTests {
    @Test func bookingsAreSortedAndUnreadOnesComeLast() {
        let model = makeModel([
            makeEntry("Закреслена", doubts: [.crossedOut]),
            makeEntry("Без дня", date: nil),
            makeEntry("Без часу", time: nil),
            makeEntry("Пізно", time: "18:00"),
            makeEntry("Рано", time: "09:00"),
            makeEntry("Вчора", date: "2027-01-07", time: "20:00")
        ])

        #expect(model.bookings.map(\.name) == ["Вчора", "Рано", "Пізно", "Без часу", "Без дня"])
    }

    @Test func anOpenQuestionBlocksUntilItIsAnswered() {
        let entry = makeEntry("Катя", time: nil)
        let model = makeModel([entry, makeEntry("Оля")])

        #expect(model.canConfirm == false)
        #expect(model.bookings.map(\.name) == ["Оля"])

        model.chooseTime("18:00", for: entry.id)

        #expect(model.canConfirm)
        #expect(model.bookings.map(\.time) == ["10:00", "18:00"])
    }

    @Test func anAddedEntryJoinsTheBookings() {
        let added = makeEntry("Ніна", time: "09:00")
        let model = makeModel([makeEntry("Оля")])

        #expect(model.isNew(added))

        model.save(added)

        #expect(model.isNew(added) == false)
        #expect(model.bookings.map(\.name) == ["Ніна", "Оля"])
    }

    @Test func aKeptCrossedOutLineIsABooking() {
        let entry = makeEntry("Катя", doubts: [.crossedOut])
        let model = makeModel([entry])

        model.keepCrossedOut(entry.id)

        #expect(model.canConfirm)
        #expect(model.bookings.map(\.name) == ["Катя"])
    }

    @Test func confirmedNamesLetHerGoOn() {
        let model = makeModel([makeEntry("Катя"), makeEntry("Катя", time: "12:00")])

        #expect(model.canConfirm == false)

        model.answerNames(onePerson: ["катя"])

        #expect(model.canConfirm)
    }

    @Test func aTickedPersonalEventStaysInItsList() {
        let event = makeEntry("Стоматолог", isIncluded: false)
        let model = makeModel([event])

        #expect(model.nextScreen == .profession)

        model.toggleIncluded(event.id)

        #expect(model.personalEvents.map(\.isIncluded) == [true])
        #expect(model.bookings.isEmpty)
        #expect(model.nextScreen == .services)
    }

    @Test func aTickThatRaisesAQuestionCanBeTakenBack() {
        let event = makeEntry("Стоматолог", isIncluded: false)
        let model = makeModel([makeEntry("Оля"), event])

        model.toggleIncluded(event.id)

        #expect(model.canConfirm == false)
        #expect(model.personalEvents.map(\.id) == [event.id])

        model.toggleIncluded(event.id)

        #expect(model.canConfirm)
    }

    @Test func anEventMergedWithABookingLeavesThePersonalList() {
        var event = makeEntry("Катя манікюр", isIncluded: false)
        let model = makeModel([makeEntry("Катя"), event])

        event.name = "Катя"
        event.isIncluded = true
        model.save(event)

        #expect(model.bookings.map(\.id) == [event.id])
        #expect(model.personalEvents.isEmpty)
    }

    @Test func withEveryEntryDeletedSheGoesOnWithoutBookings() {
        let entry = makeEntry("Катя", time: nil)
        let model = makeModel([entry])

        model.delete(entry.id)

        #expect(model.canConfirm)
        #expect(model.nextScreen == .profession)
    }

    @Test func aRejectedProfessionIsNotAskedAgain() {
        let model = ReviewViewModel(review: ImportReview(entries: []), profession: "перукар")

        model.rejectProfession()

        #expect(model.profession == nil)
    }

    private func makeModel(_ entries: [ImportedEntry]) -> ReviewViewModel {
        ReviewViewModel(review: ImportReview(entries: entries), profession: nil)
    }

    private func makeEntry(
        _ name: String,
        date: String? = "2027-01-08",
        time: String? = "10:00",
        doubts: Set<ImportDoubt> = [],
        isIncluded: Bool = true
    ) -> ImportedEntry {
        ImportedEntry(
            id: UUID(),
            date: date,
            time: time,
            name: name,
            source: .photo,
            doubts: doubts,
            isIncluded: isIncluded
        )
    }
}
