import Foundation
import Observation

@MainActor
@Observable
final class CalendarSourceViewModel: CalendarSourceControl {
    let source: CalendarSource
    private(set) var isConnected = false
    private(set) var account: String?
    private(set) var calendars: [ExternalCalendar] = []
    private(set) var selectedIds: Set<String> = []

    private let sampleAccount: String?
    private let sampleCalendars: [ExternalCalendar]

    init(
        source: CalendarSource,
        sampleAccount: String?,
        sampleCalendars: [ExternalCalendar]
    ) {
        self.source = source
        self.sampleAccount = sampleAccount
        self.sampleCalendars = sampleCalendars
    }

    var statusText: String {
        guard isConnected else { return String(localized: "calendars.status.disconnected") }

        return account ?? String(localized: "calendars.status.connected")
    }

    func connect() {
        isConnected = true
        account = sampleAccount
        calendars = sampleCalendars
        selectedIds = sampleCalendars.defaultSelection
    }

    func disconnect() {
        isConnected = false
        account = nil
        calendars = []
        selectedIds = []
    }

    func toggle(_ id: String) {
        if selectedIds.contains(id) {
            selectedIds.remove(id)
        } else {
            selectedIds.insert(id)
        }
    }

    func isSelected(_ id: String) -> Bool {
        selectedIds.contains(id)
    }
}
