struct ShownWindow: Equatable {
    let id: String
    let isBooked: Bool
    let isBookedOnline: Bool

    init(_ slot: Slot) {
        id = slot.id ?? Slot.documentId(date: slot.date, time: slot.time)
        isBooked = slot.isBooked
        isBookedOnline = slot.isBooked && slot.bookedOnline == true
    }
}
