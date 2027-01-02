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

    static let maxPages = 5

    var text = ""
    private(set) var pages: [PhotoPage] = []
    private(set) var selectedCalendarIds: Set<String>
    private(set) var confirmedCalendarIds: Set<String> = []
    private(set) var openedSource = CalendarSource.iPhone
    private(set) var hasConsent = false
    private(set) var pendingSource: Source?
    private(set) var isReadingShown = false
    private(set) var readingPage: PhotoPage?
    private(set) var isAddingPages = false
    private(set) var hasFailedPhoto = false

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
        selectedCalendarIds = calendars
            .filter { $0.source == .iPhone }
            .defaultSelection
    }

    var canReadText: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var freePages: Int {
        Self.maxPages - pages.count
    }

    var unreadPagesCount: Int {
        pages.count - readCounts.count
    }

    var readPagesCount: Int {
        readCounts.count
    }

    var readEntriesCount: Int {
        readCounts.values.reduce(0, +)
    }

    var hasReadAllPages: Bool {
        pages.isEmpty == false && unreadPagesCount == 0
    }

    var hasImport: Bool {
        (hasSentText && canReadText) || readCounts.isEmpty == false || confirmedCalendarIds.isEmpty == false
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

    func addPhotos(_ loads: [@MainActor () async -> PhotoPage?]) {
        guard isAddingPages == false, loads.isEmpty == false else { return }

        isAddingPages = true
        hasFailedPhoto = false

        Task {
            for load in loads {
                if let page = await load() {
                    addPages([page])
                } else {
                    hasFailedPhoto = true
                }
            }

            isAddingPages = false
        }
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

    var openedCalendars: [ExternalCalendar] {
        calendars(of: openedSource)
    }

    func isConnected(_ source: CalendarSource) -> Bool {
        confirmedIds(of: source).isEmpty == false
    }

    func openCalendars(_ source: CalendarSource) {
        let confirmed = confirmedIds(of: source)

        openedSource = source
        selectedCalendarIds = confirmed.isEmpty ? openedCalendars.defaultSelection : confirmed
    }

    func toggleCalendar(_ id: String) {
        selectedCalendarIds.formSymmetricDifference([id])
    }

    func confirmCalendars() {
        confirmedCalendarIds.subtract(confirmedIds(of: openedSource))
        confirmedCalendarIds.formUnion(selectedCalendarIds)
    }

    private func calendars(of source: CalendarSource) -> [ExternalCalendar] {
        calendars.filter { $0.source == source }
    }

    private func confirmedIds(of source: CalendarSource) -> Set<String> {
        confirmedCalendarIds.intersection(calendars(of: source).map(\.id))
    }

    private func readNewPages() async {
        while let page = pages.first(where: { readCounts[$0.id] == nil }) {
            readingPage = page
            let count = await readPage(page)

            guard Task.isCancelled == false else { return }

            readCounts[page.id] = count
        }

        readingPage = nil
    }
}
