import Foundation

struct MonthTableDay: Identifiable {
    let id: String
    let dateText: String
    let weekdayText: String
    let isToday: Bool
    let isPast: Bool
    let startsWeek: Bool
    let items: [ScheduleItem]
}
