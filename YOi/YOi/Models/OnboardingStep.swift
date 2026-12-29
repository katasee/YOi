enum OnboardingStep: String, Codable, CaseIterable {
    case welcome
    case windows
    case sendSchedule
    case booking
    case finished

    init?(stored value: String) {
        switch value {
        case "services", "client": self = .windows
        default: self.init(rawValue: value)
        }
    }

    var next: OnboardingStep {
        switch self {
        case .welcome: .windows
        case .windows: .sendSchedule
        case .sendSchedule: .booking
        case .booking, .finished: .finished
        }
    }
}
