@MainActor
protocol ExternalEventFeed: AnyObject {
    var events: [ExternalEvent] { get }
    var unavailableSources: [CalendarSource] { get }
}
