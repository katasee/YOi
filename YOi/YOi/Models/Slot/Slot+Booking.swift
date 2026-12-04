extension Slot {
    var guest: SlotGuest? {
        if let clientId {
            return .client(id: clientId)
        }

        return note.map(SlotGuest.note)
    }

    var isBooked: Bool {
        guest != nil
    }
}
