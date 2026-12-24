import Foundation

struct BookingNotification: Identifiable, Equatable {
    let id: String
    let clientName: String
    let serviceName: String
    let date: String
    let time: String
    let createdAt: Date
    var isSeen: Bool
}
