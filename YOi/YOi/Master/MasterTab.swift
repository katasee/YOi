import SwiftUI

enum MasterTab: CaseIterable, Identifiable {
    case schedule
    case clients
    case cabinet

    var id: Self { self }

    var systemImage: String {
        switch self {
        case .schedule: "calendar"
        case .clients: "person.2"
        case .cabinet: "square.grid.2x2"
        }
    }

    var titleKey: LocalizedStringKey {
        switch self {
        case .schedule: "tabBar.tab.schedule"
        case .clients: "tabBar.tab.clients"
        case .cabinet: "cabinet.title"
        }
    }
}
