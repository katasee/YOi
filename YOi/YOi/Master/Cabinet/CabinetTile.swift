import SwiftUI

enum CabinetTile {
    case services
    case plans
    case calendars
    case digest

    var titleKey: LocalizedStringKey {
        switch self {
        case .services: "services.title"
        case .plans: "plans.title"
        case .calendars: "profile.section.calendars"
        case .digest: "profile.digest.toggle"
        }
    }

    var systemImage: String {
        switch self {
        case .services: "tag"
        case .plans: "list.bullet"
        case .calendars: "calendar"
        case .digest: "sunrise"
        }
    }
}
