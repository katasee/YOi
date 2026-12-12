enum ScheduleItem: Identifiable {
    case slot(SlotItem)
    case plan(PlanItem)
    case externalEvent(ExternalEventItem)
    case allDayEvent(AllDayEventItem)

    var id: String {
        switch self {
        case .slot(let item): item.id
        case .plan(let item): item.id
        case .externalEvent(let item): item.id
        case .allDayEvent(let item): item.id
        }
    }
}
