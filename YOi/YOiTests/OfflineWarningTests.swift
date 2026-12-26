import Testing
@testable import YOi

@MainActor
struct OfflineWarningTests {
    @Test(arguments: [(true, false, true), (true, true, false), (false, false, false)])
    func showsOnlyOfflineWithOnlineBookingOn(isOn: Bool, isConnected: Bool, isVisible: Bool) async {
        let warning = OfflineWarning(
            connectionMonitor: FakeConnectionMonitor(isConnected: isConnected),
            pageRepository: FakeBookingPageRepository(page: page(isOn: isOn))
        )
        let listening = listen(to: warning)
        defer { listening.forEach { $0.cancel() } }
        await settle()

        #expect(warning.isVisible == isVisible)
    }

    @Test func hidesOnceTheConnectionReturns() async {
        let monitor = FakeConnectionMonitor(isConnected: false)
        let warning = OfflineWarning(
            connectionMonitor: monitor,
            pageRepository: FakeBookingPageRepository(page: page(isOn: true))
        )
        let listening = listen(to: warning)
        defer { listening.forEach { $0.cancel() } }
        await eventually { warning.isVisible }

        monitor.change(isConnected: true)

        await eventually { warning.isVisible == false }
    }

    @Test func hidesWhenThePageCannotBeRead() async {
        let pages = FakeBookingPageRepository(page: page(isOn: true))
        let warning = OfflineWarning(
            connectionMonitor: FakeConnectionMonitor(isConnected: false),
            pageRepository: pages
        )
        let listening = listen(to: warning)
        defer { listening.forEach { $0.cancel() } }
        await eventually { warning.isVisible }

        pages.failListeners()

        await eventually { warning.isVisible == false }
    }

    private func listen(to warning: OfflineWarning) -> [Task<Void, Never>] {
        [
            Task { await warning.observeConnection() },
            Task { await warning.observePage() }
        ]
    }

    private func page(isOn: Bool) -> BookingPage {
        BookingPage(isEnabled: isOn, slug: "anna", displayName: "Anna")
    }
}
