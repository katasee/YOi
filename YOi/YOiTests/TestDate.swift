import Foundation
@testable import YOi

enum TestDate {
    static func make(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int = 0,
        _ minute: Int = 0
    ) -> Date {
        let components = DateComponents(
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )

        return DateFormat.calendar.date(from: components)!
    }
}
