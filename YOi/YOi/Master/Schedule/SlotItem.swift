import Foundation

struct SlotBookingItem {
    let guestName: String
    let serviceText: String
    let priceText: String?

    init(
        slot: Slot,
        guestName: String,
        currency: Currency
    ) {
        self.guestName = guestName

        if let name = slot.serviceName, let price = slot.servicePrice {
            serviceText = name
            priceText = ServiceFormat.price(price, currency: currency)
        } else {
            serviceText = String(localized: "service.none")
            priceText = nil
        }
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
