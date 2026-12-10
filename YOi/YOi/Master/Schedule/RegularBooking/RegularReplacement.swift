import Foundation

struct RegularReplacement: ScheduleReplacement {
    let plans: WindowReplacement?
    let entries: [ConflictEntry]
    let message: String

    init?(bookings: [ConflictEntry], plans: WindowReplacement?) {
        if bookings.isEmpty {
            guard let plans else { return nil }

            message = plans.message
        } else {
            message = plans == nil
                ? String(localized: "schedule.regular.replaceMessage")
                : String(localized: "schedule.regular.replaceAllMessage")
        }

        self.plans = plans
        entries = bookings + (plans?.entries ?? [])
    }
}
