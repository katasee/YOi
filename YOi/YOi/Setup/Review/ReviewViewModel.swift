import Foundation
import Observation

@MainActor
@Observable
final class ReviewViewModel {
    private(set) var questions: [ImportQuestion] = []
    private(set) var bookings: [ImportedEntry] = []
    private(set) var personalEvents: [ImportedEntry] = []
    private(set) var profession: String?
    private(set) var isProfessionConfirmed = false

    private var review: ImportReview
    private var personalIds: Set<UUID>

    init(review: ImportReview, profession: String?) {
        self.review = review
        self.profession = profession
        personalIds = Set(review.entries.filter { $0.isIncluded == false }.map(\.id))
        refresh()
    }

    var question: ImportQuestion? {
        questions.first
    }

    var canConfirm: Bool {
        questions.isEmpty
    }

    var hasBookings: Bool {
        review.entries.contains(where: \.isIncluded)
    }

    var nextScreen: SetupScreen {
        hasBookings ? .services : .profession
    }

    func confirmProfession() {
        isProfessionConfirmed = true
    }

    func rejectProfession() {
        profession = nil
    }

    func isNew(_ entry: ImportedEntry) -> Bool {
        review.entries.contains { $0.id == entry.id } == false
    }

    func save(_ entry: ImportedEntry) {
        let count = review.entries.count
        review.save(entry)

        if review.entries.count < count {
            personalIds.remove(entry.id)
        }

        refresh()
    }

    func delete(_ id: UUID) {
        review.delete(id)
        refresh()
    }

    func toggleIncluded(_ id: UUID) {
        review.toggleIncluded(id)
        refresh()
    }

    func chooseTime(_ time: String, for id: UUID) {
        review.chooseTime(time, for: id)
        refresh()
    }

    func keepCrossedOut(_ id: UUID) {
        review.keepCrossedOut(id)
        refresh()
    }

    func answerNames(onePerson: Set<RepeatedName.ID>) {
        review.answerNames(onePerson: onePerson)
        refresh()
    }

    private func refresh() {
        questions = review.questions

        let asked = Set(question?.entries.map(\.id) ?? [])
        let sorted = review.entries.sorted { Self.order($0) < Self.order($1) }

        bookings = sorted.filter { personalIds.contains($0.id) == false && asked.contains($0.id) == false }
        personalEvents = sorted.filter { personalIds.contains($0.id) }
    }

    private static func order(_ entry: ImportedEntry) -> (Int, String, Int, String) {
        (
            entry.date == nil ? 1 : 0,
            entry.date ?? "",
            entry.time == nil ? 1 : 0,
            entry.time ?? ""
        )
    }
}
