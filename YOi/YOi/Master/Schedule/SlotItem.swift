import Foundation

struct SlotBookingItem {
    let guestName: String
    let serviceText: String

    init(
        slot: Slot,
        guestName: String,
        currency: Currency
    ) {
        self.guestName = guestName
        serviceText = ServiceFormat.summary(
            name: slot.serviceName,
            price: slot.servicePrice,
            currency: currency
        )
    }
}

struct SlotItem: Identifiable {
    let shownWindow: ShownWindow
    let timeText: String
    let isPast: Bool
    let booking: SlotBookingItem?
    let conflict: PlanConflict?

    init(
        slot: Slot,
        guestName: String,
        conflict: PlanConflict?,
        now: Date,
        currency: Currency
    ) {
        shownWindow = ShownWindow(slot)
        timeText = DateFormat.displayTime(slot.time)
        isPast = slot.isPast(now: now)
        booking = slot.isBooked
            ? SlotBookingItem(
                slot: slot,
                guestName: guestName,
                currency: currency
            )
            : nil
        self.conflict = conflict
    }

    var id: String {
        shownWindow.id
    }
}
