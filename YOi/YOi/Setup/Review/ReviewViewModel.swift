import Foundation
import Observation

@MainActor
@Observable
final class ReviewViewModel {
    private(set) var entries: [ImportedEntry]
    private(set) var questions: [ImportQuestion]
    private(set) var bookings: [ImportedEntry] = []
    private(set) var personalEvents: [ImportedEntry] = []
    private(set) var profession: String?
    private(set) var isProfessionConfirmed = false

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

    func rejectProfession() {
        profession = nil
    }

    func isNew(_ entry: ImportedEntry) -> Bool {
        entries.contains { $0.id == entry.id } == false
    }

    func save(_ entry: ImportedEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
        } else {
            entries.append(entry)
        }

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

    func answerNames(onePerson: Set<RepeatedName.ID>) {
        guard case .repeatedNames(let names) = question else { return }

        let different = names.filter { onePerson.contains($0.id) == false }

        questions.removeFirst()
        questions += different
            .map { bookings(named: $0.name) }
            .filter { $0.count > 1 }
            .map { .tellApart($0) }
        refreshLists()
    }

    private func settle(_ id: UUID) {
        questions.removeAll { question in
            question.entries.contains { $0.id == id }
        }
        questions = questions.compactMap(recounted)

        if hasBookings == false {
            questions = []
        }

        refreshLists()
    }

    private func recounted(_ question: ImportQuestion) -> ImportQuestion? {
        guard case .repeatedNames(let names) = question else { return question }

        let repeated = names
            .map { RepeatedName(id: $0.id, name: $0.name, count: bookings(named: $0.name).count) }
            .filter { $0.count > 1 }

        return repeated.isEmpty ? nil : .repeatedNames(repeated)
    }

    private func bookings(named name: String) -> [ImportedEntry] {
        entries.filter { $0.isIncluded && $0.name == name }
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
