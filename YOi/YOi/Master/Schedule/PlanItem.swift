import Foundation

struct PlanItem: Identifiable {
    let id: String
    let timeText: String
    let emoji: String
    let name: String
    let endText: String
    let isPast: Bool

    init(plan: PlanEvent, now: Date) {
        id = plan.id ?? ""
        timeText = DateFormat.displayTime(plan.startTime)
        emoji = plan.emoji
        name = plan.name
        endText = DateFormat.displayTime(plan.endTime)
        isPast = plan.isPast(now: now)
    }

    var title: String {
        "\(emoji) \(name)"
    }
}
