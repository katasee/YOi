import Foundation
import Observation

@MainActor
@Observable
final class RegularBookingViewModel {
    var days: MonthDaySelection
    let subtitle: String
    private(set) var isConfirmingReplace = false

    private var fillTimes: FillTimes

    private let booking: SlotBooking
    private let context: BookingContext
    private let bookedGuests: [String: SlotGuest]
    private let onlineIds: Set<String>
    private let existingIds: Set<String>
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
        bookedGuests = Dictionary(
            context.slots.compactMap { slot in slot.guest.map { (Self.documentId(slot), $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        onlineIds = Set(context.slots.map(ShownWindow.init).filter(\.isBookedOnline).map(\.id))
        existingIds = Set(context.slots.map(Self.documentId))
        self.now = now
        self.slotRepository = slotRepository
    }

    var times: [TimeChipItem] {
        fillTimes.items
    }

    var bookingCount: Int {
        candidates(now: now).count
    }

    var canBook: Bool {
        bookingCount > 0 && conflictNotice?.blocksConfirm != true
    }

    var conflictNotice: ConflictNotice? {
        let planNotice = check.notice
        let taken = takenEntries(ConflictEntry.init(taken:guestName:))

        guard planNotice?.blocksConfirm != true, taken.isEmpty == false else { return planNotice }

        return .taken(taken)
    }

    var dayConflicts: [String: PlanConflict] {
        check.dayConflicts.merging(takenSlots.map { ($0.date, .overlap) }, uniquingKeysWith: max)
    }

    var replacement: RegularReplacement? {
        let check = check
        let plans = check.replacement

        guard plans != nil || check.notice?.blocksConfirm != true else { return nil }

        return RegularReplacement(bookings: takenEntries(ConflictEntry.init(replaced:guestName:)), plans: plans)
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

    func startConfirmingReplace() {
        isConfirmingReplace = true
    }

    func stopConfirmingReplace() {
        isConfirmingReplace = false
    }

    func book(now: Date = .now) -> AddedNotice? {
        save(candidates(now: now))
    }

    func bookReplacing(now: Date = .now) -> AddedNotice? {
        guard replacement != nil else { return nil }

        return save(selectedSlots(excluding: [], now: now))
    }

    private func save(_ slots: [Slot]) -> AddedNotice? {
        guard slots.isEmpty == false else { return nil }

        do {
            try slotRepository.addBooked(slots, booking, replacingOnline: onlineIds)
            return AddedNotice(kind: .bookings, outcome: .saved(dates: slots.map(\.date)))
        } catch {
            return AddedNotice(kind: .bookings, outcome: .failed)
        }
    }

    private var check: WindowPlanCheck {
        WindowPlanCheck(
            windows: candidates(now: now).filter { existingIds.contains(Self.documentId($0)) == false },
            plans: context.plans,
            selectedDayCount: days.selected.count,
            now: now
        )
    }

    private var takenSlots: [Slot] {
        selectedSlots(excluding: [], now: now).filter { bookedGuests[Self.documentId($0)] != nil }
    }

    private func takenEntries(_ entry: (Slot, String) -> ConflictEntry) -> [ConflictEntry] {
        takenSlots.compactMap { slot in
            bookedGuests[Self.documentId(slot)].map { entry(slot, context.directory.name(for: $0)) }
        }
    }

    private func candidates(now: Date) -> [Slot] {
        selectedSlots(excluding: Set(bookedGuests.keys), now: now)
    }

    private func selectedSlots(excluding ids: Set<String>, now: Date) -> [Slot] {
        Slot.missing(
            days: days.selected,
            times: fillTimes.selected,
            existingIds: ids,
            now: DateFormat.calendar.startOfDay(for: now)
        )
    }

    private static func documentId(_ slot: Slot) -> String {
        Slot.documentId(date: slot.date, time: slot.time)
    }
}
