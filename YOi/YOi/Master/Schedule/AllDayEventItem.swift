import SwiftUI

struct AllDayEventItem: Identifiable {
    let id: String
    let title: String
    let sourceText: String
    let color: Color

    init(event: ExternalEvent) {
        id = event.id
        title = event.displayTitle
        sourceText = event.source.name
        color = event.displayColor
    }
}
