import Observation

@MainActor
protocol CalendarSourceControl: AnyObject, Observable {
    var source: CalendarSource { get }
    var account: String? { get }
    var calendars: [ExternalCalendar] { get }
    var statusText: String { get }
    var isConnected: Bool { get }
    var hasLostAccess: Bool { get }
    func isSelected(_ id: String) -> Bool
    func toggle(_ id: String)
    func disconnect()
}
