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
final class GoogleCalendar: CalendarSourceControl {
    private enum Key {
        static let selectedIds = "googleCalendar.selectedIds"
    }

    private(set) var account: String?
    private(set) var calendars: [ExternalCalendar] = []
    private(set) var selectedIds: Set<String>

    private var isConnecting = false
    private var disconnectTask: Task<Void, Never>?
    private let repository: GoogleCalendarRepository
    private let toastCenter: ToastCenter
    private let defaults: UserDefaults

    init(
        repository: GoogleCalendarRepository,
        toastCenter: ToastCenter,
        defaults: UserDefaults = .standard
    ) {
        self.repository = repository
        self.toastCenter = toastCenter
        self.defaults = defaults
        selectedIds = Set(defaults.stringArray(forKey: Key.selectedIds) ?? [])
    }

    var isConnected: Bool { account != nil }

    var source: CalendarSource { .google }

    var statusText: String {
        account ?? String(localized: "calendars.status.disconnected")
    }

    func restore() async {
        guard let restored = await repository.restore(), account == nil else { return }

        account = restored
        let calendars = (try? await repository.calendars()) ?? []

        guard account == restored else { return }

        self.calendars = calendars
    }

    func connect() async -> Bool {
        guard isConnecting == false else { return false }

        isConnecting = true
        defer { isConnecting = false }
        await disconnectTask?.value

        do {
            guard let connected = try await repository.connect() else { return false }

            let calendars = try await calendarsOrDisconnect()
            account = connected
            self.calendars = calendars
            selectedIds = calendars.defaultSelection
            save()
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
        account = nil
        calendars = []
        selectedIds = []
        save()
        disconnectTask = Task { [repository] in
            await repository.disconnect()
        }
    }

    func toggle(_ id: String) {
        selectedIds.formSymmetricDifference([id])
        save()
    }

    func isSelected(_ id: String) -> Bool {
        selectedIds.contains(id)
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
