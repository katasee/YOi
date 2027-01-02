import Foundation
import Observation

@MainActor
@Observable
final class ReviewViewModel {
    private(set) var entries: [ImportedEntry]
    private(set) var questions: [ImportQuestion]
    private(set) var bookings: [ImportedEntry] = []
    private(set) var personalEvents: [ImportedEntry] = []
    private(set) var isProfessionConfirmed = false

    let profession: String?

    private let personalIds: Set<UUID>

    init(
        entries: [ImportedEntry],
        questions: [ImportQuestion],
        profession: String?
    ) {
        self.entries = entries
        self.questions = questions
        self.profession = profession
        personalIds = Set(entries.filter { $0.isIncluded == false }.map(\.id))
        refreshLists()
    }

    var question: ImportQuestion? {
        questions.first
    }

    var canConfirm: Bool {
        questions.isEmpty
    }

    var hasBookings: Bool {
        entries.contains(where: \.isIncluded)
    }

    var nextScreen: SetupScreen {
        hasBookings ? .services : .profession
    }

    func confirmProfession() {
        isProfessionConfirmed = true
    }

    func save(_ entry: ImportedEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }

        entries[index] = entry
        settle(entry.id)
    }

    func delete(_ id: UUID) {
        entries.removeAll { $0.id == id }
        settle(id)
    }

    func toggleIncluded(_ id: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }

        entries[index].isIncluded.toggle()
        refreshLists()
    }

    func chooseTime(_ time: String, for entry: ImportedEntry) {
        var answered = entry
        answered.time = time
        answered.timeChoices = []
        save(answered)
    }

    func keepCrossedOut(_ entry: ImportedEntry) {
        var kept = entry
        kept.doubts.remove(.crossedOut)
        save(kept)
    }

    func answerNames(_ names: [RepeatedName], onePerson: Set<RepeatedName.ID>) {
        let different = names.filter { onePerson.contains($0.id) == false }

        questions.removeAll { $0 == .repeatedNames(names) }
        questions += different.map { repeated in
            .tellApart(entries.filter { $0.name == repeated.name })
        }
        refreshLists()
    }

    private func settle(_ id: UUID) {
        questions.removeAll { question in
            question.entries.contains { $0.id == id }
        }

        if hasBookings == false {
            questions = []
        }

        refreshLists()
    }

    private func refreshLists() {
        let asked = Set(question?.entries.map(\.id) ?? [])
        let sorted = entries.sorted { Self.order($0) < Self.order($1) }

        bookings = sorted.filter { personalIds.contains($0.id) == false && asked.contains($0.id) == false }
        personalEvents = sorted.filter { personalIds.contains($0.id) && asked.contains($0.id) == false }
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
