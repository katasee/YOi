struct SlotBooking: Equatable {
    let guest: SlotGuest
    let serviceId: String?
    let serviceName: String?
    let servicePrice: Int?

    init(guest: SlotGuest, service: Service?) {
        self.guest = guest
        serviceId = service?.id
        serviceName = service?.name
        servicePrice = service?.price
    }

    init?(bookedSlot slot: Slot) {
        guard let guest = slot.guest else { return nil }

        self.guest = guest
        serviceId = slot.serviceId
        serviceName = slot.serviceName
        servicePrice = slot.servicePrice
    }
}
