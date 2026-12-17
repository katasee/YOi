import Foundation

enum GoogleCalendarError: Error {
    case expired
    case missingScopes
    case unavailable
}

protocol GoogleCalendarRepository: Sendable {
    @MainActor var account: String? { get }
    @MainActor func connect() async throws -> String?
    @MainActor func calendars() async throws -> [ExternalCalendar]
    @MainActor func events(in calendars: [ExternalCalendar], from start: Date, to end: Date) async throws -> [ExternalEvent]
    @MainActor func disconnect() async
}
