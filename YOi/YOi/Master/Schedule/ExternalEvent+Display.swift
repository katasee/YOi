import SwiftUI

extension ExternalEvent {
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)

        return trimmed.isEmpty ? String(localized: "schedule.externalEvent.untitled") : trimmed
    }

    var displayColor: Color {
        Color(hex: colorHex) ?? .textSecondary
    }
}
