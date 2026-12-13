import Foundation
import Testing
@testable import YOi

@MainActor
struct CalendarSourceViewModelTests {
    @Test func connectSelectsOwnedCalendars() {
        let viewModel = makeViewModel(source: .google)

        viewModel.connect()

        #expect(viewModel.isConnected)
        #expect(viewModel.selectedIds == ["home"])
        #expect(viewModel.statusText == "kate@gmail.com")
    }

    @Test func iPhoneStatusSaysConnected() {
        let viewModel = makeViewModel(source: .iPhone)

        viewModel.connect()

        #expect(viewModel.statusText == String(localized: "calendars.status.connected"))
    }

    @Test func toggleFlipsOneCalendar() {
        let viewModel = makeViewModel(source: .iPhone)
        viewModel.connect()

        viewModel.toggle("birthdays")
        viewModel.toggle("home")

        #expect(viewModel.selectedIds == ["birthdays"])
    }

    @Test func disconnectClearsEverything() {
        let viewModel = makeViewModel(source: .google)
        viewModel.connect()

        viewModel.disconnect()

        #expect(viewModel.isConnected == false)
        #expect(viewModel.account == nil)
        #expect(viewModel.calendars.isEmpty)
        #expect(viewModel.selectedIds.isEmpty)
        #expect(viewModel.statusText == String(localized: "calendars.status.disconnected"))
    }

    private func makeViewModel(source: CalendarSource) -> CalendarSourceViewModel {
        CalendarSourceViewModel(
            source: source,
            sampleAccount: source == .google ? "kate@gmail.com" : nil,
            sampleCalendars: [
                calendar("home", isOwned: true, source: source),
                calendar("birthdays", isOwned: false, source: source),
            ]
        )
    }

    private func calendar(
        _ id: String,
        isOwned: Bool,
        source: CalendarSource
    ) -> ExternalCalendar {
        ExternalCalendar(
            id: id,
            name: "Name",
            account: "iCloud",
            colorHex: "#4285F4",
            isOwned: isOwned,
            source: source
        )
    }
}
