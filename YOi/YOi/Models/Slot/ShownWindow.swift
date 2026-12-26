struct ShownWindow: Equatable {
    let id: String
    let date: String
    let time: String
    let guest: SlotGuest?
    let isBookedOnline: Bool

    init(_ slot: Slot) {
        id = slot.id ?? Slot.documentId(date: slot.date, time: slot.time)
        date = slot.date
        time = slot.time
        guest = slot.guest
        isBookedOnline = slot.isBooked && slot.bookedOnline == true
    }
}
