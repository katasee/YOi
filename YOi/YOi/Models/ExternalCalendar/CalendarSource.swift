import Foundation

enum CalendarSource: String, CaseIterable, Identifiable, Hashable {
    case iPhone
    case google

    var id: String { rawValue }

    var brand: String {
        switch self {
        case .iPhone: "iPhone"
        case .google: "Google"
        }
    }

    var name: String {
        switch self {
        case .iPhone: String(localized: "calendars.source.iPhone")
        case .google: String(localized: "calendars.source.google")
        }
    }
}
