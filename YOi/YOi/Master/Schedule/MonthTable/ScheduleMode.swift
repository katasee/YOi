import SwiftUI

enum ScheduleMode: ScheduleTab {
    case week
    case month

    var id: Self { self }

    var titleKey: LocalizedStringKey {
        switch self {
        case .week: "schedule.mode.week"
        case .month: "schedule.mode.month"
        }
    }
}
