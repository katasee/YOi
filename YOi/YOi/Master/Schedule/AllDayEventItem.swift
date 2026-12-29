import SwiftUI

struct AllDayEventItem: Identifiable {
    let id: String
    let title: String
    let color: Color
    let isPast: Bool

    init(event: ExternalEvent, now: Date) {
        id = event.id
        title = event.displayTitle
        color = event.displayColor
        isPast = event.isPast(now: now)
    }
}
