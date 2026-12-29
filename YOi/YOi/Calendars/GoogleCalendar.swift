import Foundation
import Observation

private extension ToastMessage {
    static var calendarConnectFailed: ToastMessage {
        ToastMessage(text: String(localized: "calendars.failure.connect"), style: .failure)
    }

    static var calendarScopesMissing: ToastMessage {
        ToastMessage(text: String(localized: "calendars.failure.scopes"), style: .failure)
    }
}

@MainActor
@Observable
final class GoogleCalendar: ExternalEventFeed, CalendarSourceControl {
    private enum Key {
        static let selectedIds = "googleCalendar.selectedIds"
    }

    private static let refreshInterval = Duration.seconds(300)

    private(set) var account: String?
    private(set) var calendars: [ExternalCalendar] = []
    private(set) var selectedIds: Set<String>
    private(set) var events: [ExternalEvent] = []

    private var failure: GoogleCalendarError?
    private var isConnecting = false
    private var disconnectTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private let repository: GoogleCalendarRepository
    private let toastCenter: ToastCenter
    private let defaults: UserDefaults
    private let now: () -> Date

    init(
        repository: GoogleCalendarRepository,
        toastCenter: ToastCenter,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = { .now }
    ) {
        self.repository = repository
        self.toastCenter = toastCenter
        self.defaults = defaults
        self.now = now
        account = repository.account
        selectedIds = Set(defaults.stringArray(forKey: Key.selectedIds) ?? [])
    }

    var isConnected: Bool { account != nil }

    var hasLostAccess: Bool { isConnected && failure == .expired }

    var needsConnect: Bool {
        isConnected == false || hasLostAccess
    }

    var source: CalendarSource { .google }

    var statusText: String {
        if failure == .expired {
            return String(localized: "calendars.status.reconnect")
        }

        return account ?? String(localized: "calendars.status.disconnected")
    }

    var unavailableSources: [CalendarSource] {
        isConnected && failure != nil ? [.google] : []
    }

    func connect() async -> Bool {
        guard isConnecting == false else { return false }

        isConnecting = true
        defer { isConnecting = false }
        refreshTask?.cancel()
        await disconnectTask?.value

        do {
            guard let connected = try await repository.connect() else { return false }

            let calendars = try await calendarsOrDisconnect()

            if connected != account {
                selectedIds = calendars.defaultSelection
                events = []
            }

            account = connected
            self.calendars = calendars
            failure = nil
            save()
            startRefresh()
            return true
        } catch GoogleCalendarError.missingScopes {
            toastCenter.show(.calendarScopesMissing)
            return false
        } catch {
            toastCenter.show(.calendarConnectFailed)
            return false
        }
    }

    func disconnect() {
        refreshTask?.cancel()
        account = nil
        calendars = []
        selectedIds = []
        events = []
        failure = nil
        save()
        disconnectTask = Task { [repository] in
            await repository.disconnect()
        }
    }

    func toggle(_ id: String) {
        selectedIds.formSymmetricDifference([id])

        if selectedIds.contains(id) == false {
            events.removeAll { $0.id.hasPrefix("\(id)|") }
        }

        save()
        startRefresh()
    }

    func isSelected(_ id: String) -> Bool {
        selectedIds.contains(id)
    }

    func refresh() async {
        guard isConnected else { return }

        startRefresh()
        await refreshTask?.value
    }

    func keepRefreshed() async {
        while Task.isCancelled == false {
            await refresh()
            try? await Task.sleep(for: Self.refreshInterval)
        }
    }

    private func startRefresh() {
        refreshTask?.cancel()
        refreshTask = Task {
            await load()
        }
    }

    private func load() async {
        let start = Slot.liveMonthsStartDate(now: now())
        let end = DateFormat.calendar.date(byAdding: .year, value: 1, to: now()) ?? now()

        do {
            let calendars = try await repository.calendars()
            let selected = calendars.filter { selectedIds.contains($0.id) }
            let events = try await repository.events(in: selected, from: start, to: end)

            guard Task.isCancelled == false else { return }

            self.calendars = calendars
            self.events = events
            failure = nil
        } catch {
            guard Task.isCancelled == false else { return }

            failure = error as? GoogleCalendarError ?? .unavailable
        }
    }

    private func calendarsOrDisconnect() async throws -> [ExternalCalendar] {
        do {
            return try await repository.calendars()
        } catch {
            await repository.disconnect()
            throw error
        }
    }

    private func save() {
        defaults.set(selectedIds.sorted(), forKey: Key.selectedIds)
    }
}
