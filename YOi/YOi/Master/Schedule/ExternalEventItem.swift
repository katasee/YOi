import SwiftUI

struct ExternalEventItem: Identifiable {
    let id: String
    let timeText: String
    let endText: String
    let title: String
    let originText: String
    let color: Color
    let isPast: Bool

    init(
        event: ExternalEvent,
        start: String,
        end: String,
        now: Date
    ) {
        id = event.id
        timeText = DateFormat.displayTime(start)
        endText = DateFormat.displayTime(end)
        title = event.displayTitle
        originText = event.calendarName.contains("@")
            ? event.source.name
            : "\(event.calendarName) · \(event.source.name)"
        color = event.displayColor
        isPast = event.isPast(now: now)
    }
}
