enum GoogleCalendarError: Error {
    case expired
    case missingScopes
    case unavailable
}

protocol GoogleCalendarRepository: Sendable {
    @MainActor func restore() async -> String?
    @MainActor func connect() async throws -> String?
    @MainActor func calendars() async throws -> [ExternalCalendar]
    @MainActor func disconnect() async
}
