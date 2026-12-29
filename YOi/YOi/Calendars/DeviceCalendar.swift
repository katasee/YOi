import Foundation
import Observation

enum DeviceCalendarStatus {
    case disconnected
    case connected
    case denied
}

@MainActor
@Observable
final class DeviceCalendar: ExternalEventFeed, CalendarSourceControl {
    private enum Key {
        static let isConnected = "deviceCalendar.isConnected"
        static let selectedIds = "deviceCalendar.selectedIds"
    }

    private(set) var status: DeviceCalendarStatus = .disconnected
    private(set) var calendars: [ExternalCalendar] = []
    private(set) var selectedIds: Set<String>
    private(set) var events: [ExternalEvent] = []

    private var wantsConnection: Bool
    private var loadTask: Task<Void, Never>?
    private let repository: DeviceCalendarRepository
    private let defaults: UserDefaults
    private let now: () -> Date

    init(
        repository: DeviceCalendarRepository,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = { .now }
    ) {
        self.repository = repository
        self.defaults = defaults
        self.now = now
        wantsConnection = defaults.bool(forKey: Key.isConnected)
        selectedIds = Set(defaults.stringArray(forKey: Key.selectedIds) ?? [])
        updateStatus()
    }

    var source: CalendarSource { .iPhone }

    var account: String? { nil }

    var statusText: String {
        switch status {
        case .disconnected: String(localized: "calendars.status.disconnected")
        case .connected: String(localized: "calendars.status.connected")
        case .denied: String(localized: "calendars.status.denied")
        }
    }

    var isConnected: Bool { status == .connected }

    var hasLostAccess: Bool { wantsConnection && status == .denied }

    var unavailableSources: [CalendarSource] {
        hasLostAccess ? [.iPhone] : []
    }

    func connect() async -> Bool {
        if repository.access == .notDetermined {
            _ = await repository.requestAccess()
        }

        guard repository.access == .granted else {
            updateStatus()
            return false
        }

        wantsConnection = true
        selectedIds = repository.calendars().defaultSelection
        save()
        reload()
        return true
    }

    func disconnect() {
        loadTask?.cancel()
        wantsConnection = false
        selectedIds = []
        calendars = []
        events = []
        save()
        updateStatus()
    }

    func toggle(_ id: String) {
        selectedIds.formSymmetricDifference([id])
        save()
        reload()
    }

    func isSelected(_ id: String) -> Bool {
        selectedIds.contains(id)
    }

    func observeChanges() async {
        reload()

        for await _ in repository.changes() {
            reload()
        }
    }

    private func reload() {
        loadTask?.cancel()
        updateStatus()

        guard status == .connected else {
            calendars = []
            events = []
            return
        }

        calendars = repository.calendars()
        let ids = selectedIds
        let start = Slot.liveMonthsStartDate(now: now())
        let end = DateFormat.calendar.date(byAdding: .year, value: 1, to: now()) ?? now()

        loadTask = Task { [repository] in
            let events = await repository.events(calendarIds: ids, from: start, to: end)

            guard Task.isCancelled == false else { return }

            self.events = events
        }
    }

    private func updateStatus() {
        status = switch repository.access {
        case .denied: .denied
        case .granted where wantsConnection: .connected
        default: .disconnected
        }
    }

    private func save() {
        defaults.set(wantsConnection, forKey: Key.isConnected)
        defaults.set(selectedIds.sorted(), forKey: Key.selectedIds)
    }
}
