import Foundation
import Testing
@testable import YOi

@MainActor
struct ReviewViewModelTests {
    @Test func bookingsAreSortedAndUnreadOnesComeLast() {
        let model = makeModel([
            makeEntry("Без дня", date: nil),
            makeEntry("Без часу", time: nil),
            makeEntry("Пізно", time: "18:00"),
            makeEntry("Рано", time: "09:00"),
            makeEntry("Вчора", date: "2027-01-07", time: "20:00")
        ])

        #expect(model.bookings.map(\.name) == ["Вчора", "Рано", "Пізно", "Без часу", "Без дня"])
    }

    @Test func anOpenQuestionBlocksUntilItsEntryIsSaved() {
        let entry = makeEntry("Катя", time: nil)
        let model = makeModel([entry, makeEntry("Оля")], questions: [.missingTime(entry)])

        #expect(model.canConfirm == false)
        #expect(model.bookings.map(\.name) == ["Оля"])

        model.chooseTime("18:00", for: entry)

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

    @Test func deletingAnEntryRemovesItsQuestion() {
        let entry = makeEntry("Катя", time: nil)
        let model = makeModel([entry, makeEntry("Оля")], questions: [.missingTime(entry)])

        model.delete(entry.id)

        #expect(model.canConfirm)
        #expect(model.entries.map(\.name) == ["Оля"])
    }

    @Test func aKeptCrossedOutLineIsABooking() {
        let entry = makeEntry("Катя", doubts: [.crossedOut, .time])
        let model = makeModel([entry], questions: [.crossedOut(entry)])

        model.keepCrossedOut(entry)

        #expect(model.canConfirm)
        #expect(model.bookings.first?.doubts == [.time])
    }

    @Test func differentPeopleWithOneNameAreToldApart() {
        let first = makeEntry("Катя")
        let second = makeEntry("Катя", time: "12:00")
        let names = [
            RepeatedName(id: "катя", name: "Катя", count: 2),
            RepeatedName(id: "оля", name: "Оля", count: 2)
        ]
        let model = makeModel([first, second, makeEntry("Оля")], questions: [.repeatedNames(names)])

        model.answerNames(onePerson: ["оля"])

        #expect(model.questions == [.tellApart([first, second])])
    }

    @Test func aNameLeftWithOneBookingIsNoLongerAsked() {
        let deleted = makeEntry("Оля")
        let names = [
            RepeatedName(id: "марта", name: "Марта", count: 2),
            RepeatedName(id: "оля", name: "Оля", count: 2)
        ]
        let model = makeModel(
            [deleted, makeEntry("Оля"), makeEntry("Марта"), makeEntry("Марта")],
            questions: [.repeatedNames(names)]
        )

        let askedId = model.question?.id
        model.delete(deleted.id)

        #expect(model.questions == [.repeatedNames([names[0]])])
        #expect(model.question?.id == askedId)

        model.answerNames(onePerson: ["марта"])

        #expect(model.canConfirm)
    }

    @Test func aNameWithoutBookingsIsNotToldApart() {
        let event = makeEntry("Оля", isIncluded: false)
        let names = [RepeatedName(id: "оля", name: "Оля", count: 2)]
        let model = makeModel([event, makeEntry("Марта")], questions: [.repeatedNames(names)])

        model.answerNames(onePerson: [])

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

    @Test func withEveryEntryDeletedSheGoesOnWithoutBookings() {
        let entry = makeEntry("Катя")
        let names = [RepeatedName(id: "катя", name: "Катя", count: 2)]
        let model = makeModel([entry], questions: [.repeatedNames(names)])

        model.delete(entry.id)

        #expect(model.canConfirm)
        #expect(model.nextScreen == .profession)
    }

    @Test func aRejectedProfessionIsNotAskedAgain() {
        let model = ReviewViewModel(
            entries: [],
            questions: [],
            profession: "перукар"
        )

        model.rejectProfession()

        #expect(model.profession == nil)
    }

    private func makeModel(
        _ entries: [ImportedEntry],
        questions: [ImportQuestion] = []
    ) -> ReviewViewModel {
        ReviewViewModel(
            entries: entries,
            questions: questions,
            profession: nil
        )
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
