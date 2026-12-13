import Foundation

enum CalendarAccess {
    case notDetermined
    case granted
    case denied
}

protocol DeviceCalendarRepository: Sendable {
    var access: CalendarAccess { get }
    func requestAccess() async -> Bool
    func calendars() -> [ExternalCalendar]
    func events(calendarIds: Set<String>, from start: Date, to end: Date) async -> [ExternalEvent]
    func changes() -> AsyncStream<Void>
}
