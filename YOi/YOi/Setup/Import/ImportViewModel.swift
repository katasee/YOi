import Foundation
import Observation

@MainActor
@Observable
final class ImportViewModel {
    enum Source: Hashable {
        case photo
        case text
        case calendars(CalendarSource)
    }

    enum NextStep {
        case withoutBookings
        case withoutNotebook
        case review
    }

    static let maxPages = 5

    var text = ""
    private(set) var pages: [PhotoPage] = []
    private(set) var selectedCalendarIds: Set<String>
    private(set) var connectedCalendars: Set<CalendarSource> = []
    private(set) var hasConsent = false
    private(set) var pendingSource: Source?
    private(set) var isReadingShown = false
    private(set) var readingPage: PhotoPage?

    private let calendars: [ExternalCalendar]
    private let readPage: (PhotoPage) async -> Int
    private var readCounts: [PhotoPage.ID: Int] = [:]
    private var hasSentText = false
    private var readingTask: Task<Void, Never>?

    init(
        calendars: [ExternalCalendar],
        readPage: @escaping (PhotoPage) async -> Int
    ) {
        self.calendars = calendars
        self.readPage = readPage
        selectedCalendarIds = calendars.defaultSelection
    }

    var canReadText: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var freePages: Int {
        Self.maxPages - pages.count
    }

    var readPagesCount: Int {
        readCounts.count
    }

    var readEntriesCount: Int {
        readCounts.values.reduce(0, +)
    }

    var hasReadAllPages: Bool {
        pages.isEmpty == false && readCounts.count == pages.count
    }

    var nextStep: NextStep {
        if hasSentText || readCounts.isEmpty == false {
            .review
        } else if connectedCalendars.isEmpty == false {
            .withoutNotebook
        } else {
            .withoutBookings
        }
    }

    func request(_ source: Source) -> Bool {
        guard hasConsent else {
            pendingSource = source
            return false
        }

        return true
    }

    func giveConsent() -> Source? {
        hasConsent = true
        defer { pendingSource = nil }

        return pendingSource
    }

    func declineConsent() {
        pendingSource = nil
    }

    func sendText() {
        hasSentText = true
    }

    func addPages(_ new: [PhotoPage]) {
        pages.append(contentsOf: new.prefix(freePages))
    }

    func removePage(_ id: PhotoPage.ID) {
        pages.removeAll { $0.id == id }
        readCounts[id] = nil
    }

    func startReading() {
        readingTask?.cancel()
        isReadingShown = true
        readingTask = Task { await readNewPages() }
    }

    func stopReading() {
        readingTask?.cancel()
        readingPage = nil
        isReadingShown = false
    }

    func calendars(of source: CalendarSource) -> [ExternalCalendar] {
        calendars.filter { $0.source == source }
    }

    func hasSelection(in source: CalendarSource) -> Bool {
        calendars(of: source).contains { selectedCalendarIds.contains($0.id) }
    }

    func toggleCalendar(_ id: String) {
        selectedCalendarIds.formSymmetricDifference([id])
    }

    func confirmCalendars(of source: CalendarSource) {
        if hasSelection(in: source) {
            connectedCalendars.insert(source)
        } else {
            connectedCalendars.remove(source)
        }
    }

    private func readNewPages() async {
        for page in pages where readCounts[page.id] == nil {
            readingPage = page
            let count = await readPage(page)

            guard Task.isCancelled == false else { return }

            readCounts[page.id] = count
        }

        readingPage = nil
    }
}
