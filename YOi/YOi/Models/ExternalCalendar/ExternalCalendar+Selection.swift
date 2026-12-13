extension [ExternalCalendar] {
    var defaultSelection: Set<String> {
        Set(filter(\.isOwned).map(\.id))
    }
}
