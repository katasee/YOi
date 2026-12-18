import Foundation

enum DigestGreeting: CaseIterable {
    case coffee
    case todaysSchedule
    case newDay
    case deepBreath
    case goodDay
    case yourDay
    case shine
    case lovelyDay

    init(date: String) {
        let day = DateFormat.date.date(from: date)
            .flatMap { DateFormat.calendar.ordinality(of: .day, in: .era, for: $0) } ?? 0
        self = Self.allCases[day % Self.allCases.count]
    }

    var title: String {
        switch self {
        case .coffee: String(localized: "digest.greeting.coffee")
        case .todaysSchedule: String(localized: "digest.greeting.todaysSchedule")
        case .newDay: String(localized: "digest.greeting.newDay")
        case .deepBreath: String(localized: "digest.greeting.deepBreath")
        case .goodDay: String(localized: "digest.greeting.goodDay")
        case .yourDay: String(localized: "digest.greeting.yourDay")
        case .shine: String(localized: "digest.greeting.shine")
        case .lovelyDay: String(localized: "digest.greeting.lovelyDay")
        }
    }
}
