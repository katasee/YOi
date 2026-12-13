struct ExternalCalendar: Identifiable, Equatable {
    let id: String
    let name: String
    let account: String
    let colorHex: String
    let isOwned: Bool
    let source: CalendarSource
}
