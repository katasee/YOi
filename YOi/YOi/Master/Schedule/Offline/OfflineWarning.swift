import Observation

@MainActor
@Observable
final class OfflineWarning {
    private var isConnected = true
    private var isOnlineBookingOn = false

    private let connectionMonitor: ConnectionMonitor
    private let pageRepository: BookingPageRepository

    var isVisible: Bool {
        isOnlineBookingOn && isConnected == false
    }

    init(connectionMonitor: ConnectionMonitor, pageRepository: BookingPageRepository) {
        self.connectionMonitor = connectionMonitor
        self.pageRepository = pageRepository
    }

    func observeConnection() async {
        for await isConnected in connectionMonitor.observeConnection() {
            self.isConnected = isConnected
        }
    }

    func observePage() async {
        do {
            for try await page in pageRepository.observePage() {
                isOnlineBookingOn = page?.isEnabled == true
            }
        } catch {
            isOnlineBookingOn = false
        }
    }
}
