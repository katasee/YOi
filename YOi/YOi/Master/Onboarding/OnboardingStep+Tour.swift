extension OnboardingStep {
    static let guided: [OnboardingStep] = [.windows, .sendSchedule, .booking]

    var progressIndex: Int? {
        Self.guided.firstIndex(of: self)
    }

    var tab: MasterTab? {
        switch self {
        case .windows, .sendSchedule, .booking: .schedule
        case .welcome, .finished: nil
        }
    }

    var targets: [OnboardingTarget] {
        switch self {
        case .windows: [.fillMonth]
        case .sendSchedule: [.sendSchedule]
        case .booking: [.freeSlot]
        case .welcome, .finished: []
        }
    }
}
