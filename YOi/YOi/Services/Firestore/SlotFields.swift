import FirebaseFirestore

enum SlotFields {
    static func booked(_ booking: SlotBooking, sawOnlineBooking: Bool) -> [String: Any] {
        let fields: [String: Any] = [
            "clientId": booking.guest.clientId ?? FieldValue.delete(),
            "note": booking.guest.note ?? FieldValue.delete(),
            "serviceId": booking.serviceId ?? FieldValue.delete(),
            "serviceName": booking.serviceName ?? FieldValue.delete(),
            "servicePrice": booking.servicePrice ?? FieldValue.delete()
        ]

        return sawOnlineBooking ? removingFlag(from: fields) : fields
    }

    static func cleared(sawOnlineBooking: Bool) -> [String: Any] {
        let fields: [String: Any] = [
            "clientId": FieldValue.delete(),
            "note": FieldValue.delete(),
            "serviceId": FieldValue.delete(),
            "serviceName": FieldValue.delete(),
            "servicePrice": FieldValue.delete()
        ]

        return sawOnlineBooking ? removingFlag(from: fields) : fields
    }

    private static func removingFlag(from fields: [String: Any]) -> [String: Any] {
        fields.merging(["bookedOnline": FieldValue.delete()]) { $1 }
    }
}
