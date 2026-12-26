import FirebaseFirestore

struct Slot: Identifiable, Codable {
    @DocumentID var id: String?
    var date: String
    var time: String
    var clientId: String?
    var note: String?
    var serviceId: String?
    var serviceName: String?
    var servicePrice: Int?
    var bookedOnline: Bool?
}

extension Slot {
    func trustingOnlineFlag(hasPendingWrites: Bool) -> Slot {
        var slot = self
        slot.bookedOnline = hasPendingWrites ? nil : bookedOnline

        return slot
    }
}
