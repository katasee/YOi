import FirebaseFirestore

enum SlotFields {
    private static let onlineFlag = "bookedOnline"

    static func booked(_ booking: SlotBooking) -> [String: Any] {
        [
            "clientId": booking.guest.clientId ?? FieldValue.delete(),
            "note": booking.guest.note ?? FieldValue.delete(),
            "serviceId": booking.serviceId ?? FieldValue.delete(),
            "serviceName": booking.serviceName ?? FieldValue.delete(),
            "servicePrice": booking.servicePrice ?? FieldValue.delete()
        ]
    }

    static func rebooked(_ booking: SlotBooking) -> [String: Any] {
        booked(booking).merging([onlineFlag: FieldValue.delete()]) { $1 }
    }

    static var cleared: [String: Any] {
        [
            "clientId": FieldValue.delete(),
            "note": FieldValue.delete(),
            "serviceId": FieldValue.delete(),
            "serviceName": FieldValue.delete(),
            "servicePrice": FieldValue.delete(),
            onlineFlag: FieldValue.delete()
        ]
    }
}
