import Foundation
import Observation

@MainActor
@Observable
final class RegularBookingViewModel {
    var days: MonthDaySelection
    let subtitle: String

    private var fillTimes: FillTimes

    private let now: Date

    init(
        day: Date,
        time: String?,
        guestName: String,
        serviceName: String?,
        now: Date
    ) {
        var days = MonthDaySelection(month: day, now: now, markedDays: [])
        days.toggleDay(DateFormat.date.string(from: day))

        var fillTimes = FillTimes()

        if let time {
            fillTimes.addCustom(time)
        }

        self.days = days
        self.fillTimes = fillTimes
        subtitle = [guestName, serviceName].compactMap { $0 }.joined(separator: " · ")
        self.now = now
    }

    var times: [TimeChipItem] {
        fillTimes.items
    }

    var bookingCount: Int {
        Slot.missing(
            days: days.selected,
            times: fillTimes.selected,
            existingIds: [],
            now: now
        ).count
    }

    var canBook: Bool {
        bookingCount > 0
    }

    func toggleTime(_ id: String) {
        fillTimes.toggle(id)
    }

    func addCustomTime(_ time: ClockTime) {
        fillTimes.addCustom(DateFormat.storageTime(minutesOfDay: time.minutesOfDay))
    }

    func removeCustomTime(_ id: String) {
        fillTimes.removeCustom(id)
    }
}
