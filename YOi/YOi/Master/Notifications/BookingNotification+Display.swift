import Foundation

extension BookingNotification {
    var whenText: String {
        let day = DateFormat.date
            .date(from: date)
            .map(DateFormat.weekdayDayMonth.string(from:)) ?? date

        return "\(day), \(DateFormat.displayTime(time))"
    }
}
