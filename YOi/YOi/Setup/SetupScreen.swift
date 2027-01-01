enum SetupScreen: Hashable {
    static let progressSteps = 6

    case welcome
    case benefits
    case importing
    case photo
    case text
    case calendars
    case review
    case profession
    case services
    case usualServices
    case hoursDemo
    case hours
    case link
    case reminder
    case ready

    var progress: Int? {
        switch self {
        case .welcome, .benefits, .ready: nil
        case .importing, .photo, .text, .calendars: 1
        case .review, .profession: 2
        case .services, .usualServices: 3
        case .hoursDemo, .hours: 4
        case .link: 5
        case .reminder: 6
        }
    }
}
