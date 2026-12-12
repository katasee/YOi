import FirebaseFirestore
import Foundation

struct Client: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String?
    var instagram: String?
    var telegram: String?
    var phone: String?
    var messengers: [String]?
    var createdAt: Date
    var lastBookedAt: Date?
}
