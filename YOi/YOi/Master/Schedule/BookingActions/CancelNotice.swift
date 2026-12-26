import Foundation

struct CancelNotice: Identifiable {
    let id = UUID()
    let guestName: String
    let message: String
    let hint = String(localized: "schedule.cancel.hint")
    let contacts: [ClientContact]

    init?(
        slot: Slot,
        guestName: String,
        client: Client?,
        now: Date
    ) {
        let contacts = client?.contacts ?? []

        guard contacts.contains(where: \.canCarryMessage), slot.isPast(now: now) == false else { return nil }

        self.guestName = guestName
        self.contacts = contacts
        message = BookingMessage.cancelled(date: slot.date, time: slot.time)
    }
}
