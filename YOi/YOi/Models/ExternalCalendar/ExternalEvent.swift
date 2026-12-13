struct ExternalEvent: Identifiable, Equatable {
    enum Timing: Equatable {
        case allDay
        case timed(start: String, end: String)
    }

    let id: String
    let title: String
    let date: String
    let timing: Timing
    let calendarName: String
    let colorHex: String
    let source: CalendarSource
}
