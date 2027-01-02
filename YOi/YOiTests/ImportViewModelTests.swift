import Foundation
import Testing
import UIKit
@testable import YOi

@MainActor
struct ImportViewModelTests {
    @Test func nothingIsSentBeforeConsent() {
        let model = makeModel()

        let isAllowed = model.request(.text)

        #expect(isAllowed == false)
        #expect(model.pendingSource == .text)
        #expect(model.hasConsent == false)
    }

    @Test func consentContinuesWhatSheStarted() {
        let model = makeModel()
        _ = model.request(.text)

        let source = model.giveConsent()
        let isAllowed = model.request(.photo)

        #expect(source == .text)
        #expect(model.pendingSource == nil)
        #expect(isAllowed)
    }

    @Test func aRefusalIsAskedAgain() {
        let model = makeModel()
        _ = model.request(.photo)

        model.declineConsent()
        let isAllowed = model.request(.photo)

        #expect(isAllowed == false)
        #expect(model.pendingSource == .photo)
    }

    @Test func keepsAtMostFivePages() {
        let model = makeModel()

        model.addPages(makePages(3))
        model.addPages(makePages(4))

        #expect(model.pages.count == 5)
    }

    @Test func blankTextIsNotRead() {
        let model = makeModel()

        model.text = "  \n"

        #expect(model.canReadText == false)
    }

    @Test func ownCalendarsAreChosenAtFirst() {
        let model = makeModel(calendars: [
            makeCalendar("work", isOwned: true),
            makeCalendar("holidays", isOwned: false)
        ])

        #expect(model.selectedCalendarIds == ["work"])
    }

    @Test func aCalendarWithNothingChosenIsNotConnected() {
        let model = makeModel(calendars: [makeCalendar("work", isOwned: true)])
        model.confirmCalendars(of: .iPhone)
        #expect(model.nextStep == .withoutNotebook)

        model.toggleCalendar("work")
        model.confirmCalendars(of: .iPhone)

        #expect(model.connectedCalendars.isEmpty)
        #expect(model.nextStep == .withoutBookings)
    }

    @Test func aPageIsReadOnlyOnce() async {
        let reader = PageReader()
        let model = makeModel(readPage: reader.read)
        model.addPages(makePages(2))
        model.startReading()
        await eventually { model.hasReadAllPages }
        model.stopReading()

        model.addPages(makePages(1))
        model.startReading()
        await eventually { model.hasReadAllPages }

        #expect(reader.readIds == model.pages.map(\.id))
        #expect(model.readEntriesCount == 15)
        #expect(model.nextStep == .review)
    }

    @Test func aStoppedPageDoesNotCount() async {
        let reader = PageReader(isHeld: true)
        let model = makeModel(readPage: reader.read)
        model.addPages(makePages(1))
        model.startReading()
        await eventually { reader.readIds.count == 1 }

        model.stopReading()
        reader.release()
        await settle()

        #expect(model.readEntriesCount == 0)
        #expect(model.nextStep == .withoutBookings)
    }

    @Test func aRemovedPageTakesItsEntriesAway() async {
        let reader = PageReader()
        let model = makeModel(readPage: reader.read)
        model.addPages(makePages(2))
        model.startReading()
        await eventually { model.hasReadAllPages }

        model.removePage(model.pages[0].id)

        #expect(model.readEntriesCount == 5)
        #expect(model.hasReadAllPages)
    }

    private func makeModel(
        calendars: [ExternalCalendar] = [],
        readPage: @escaping (PhotoPage) async -> Int = { _ in 0 }
    ) -> ImportViewModel {
        ImportViewModel(calendars: calendars, readPage: readPage)
    }

    private func makePages(_ count: Int) -> [PhotoPage] {
        (0..<count).map { _ in PhotoPage(id: UUID(), jpeg: Data(), preview: UIImage()) }
    }

    private func makeCalendar(_ id: String, isOwned: Bool) -> ExternalCalendar {
        ExternalCalendar(
            id: id,
            name: id,
            account: "iCloud",
            colorHex: "#FF9500",
            isOwned: isOwned,
            source: .iPhone
        )
    }
}

@MainActor
private final class PageReader {
    private(set) var readIds: [PhotoPage.ID] = []
    private var isHeld: Bool
    private var continuation: CheckedContinuation<Void, Never>?

    init(isHeld: Bool = false) {
        self.isHeld = isHeld
    }

    func read(_ page: PhotoPage) async -> Int {
        readIds.append(page.id)

        if isHeld {
            await withCheckedContinuation { continuation = $0 }
        }

        return 5
    }

    func release() {
        isHeld = false
        continuation?.resume()
        continuation = nil
    }
}
