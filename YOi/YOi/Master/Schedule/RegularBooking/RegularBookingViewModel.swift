import Foundation
import Observation

@MainActor
@Observable
final class RegularBookingViewModel {
    var days: MonthDaySelection
    let subtitle: String

    private var fillTimes: FillTimes

    private let booking: SlotBooking
    private let context: BookingContext
    private let now: Date
    private let slotRepository: SlotRepository

    init(
        day: Date,
        time: String?,
        booking: SlotBooking,
        guestName: String,
        context: BookingContext,
        now: Date,
        slotRepository: SlotRepository
    ) {
        var days = MonthDaySelection(month: day, now: now, markedDays: [])
        days.toggleDay(DateFormat.date.string(from: day))

        var fillTimes = FillTimes()

        if let time {
            fillTimes.addCustom(time)
        }

        self.days = days
        self.fillTimes = fillTimes
        subtitle = [guestName, booking.serviceName].compactMap { $0 }.joined(separator: " · ")
        self.booking = booking
        self.context = context
        self.now = now
        self.slotRepository = slotRepository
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
