import SwiftUI

struct AllDayEventItem: Identifiable {
    let id: String
    let title: String
    let originText: String
    let color: Color
    let isPast: Bool

    init(event: ExternalEvent, now: Date) {
        id = event.id
        title = event.displayTitle
        originText = event.source.name
        color = event.displayColor
        isPast = event.isPast(now: now)
    }
}
