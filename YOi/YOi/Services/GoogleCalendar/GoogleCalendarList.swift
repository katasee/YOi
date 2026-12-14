struct GoogleCalendarList: Decodable {
    struct Entry: Decodable {
        let id: String
        let summary: String
        let summaryOverride: String?
        let backgroundColor: String?
        let accessRole: String
    }

    let items: [Entry]?
    let nextPageToken: String?
}

extension GoogleCalendarList.Entry {
    func calendar(account: String) -> ExternalCalendar {
        ExternalCalendar(
            id: id,
            name: summaryOverride ?? summary,
            account: account,
            colorHex: backgroundColor ?? "",
            isOwned: accessRole == "owner",
            source: .google
        )
    }
}
