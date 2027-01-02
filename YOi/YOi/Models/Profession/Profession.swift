import Foundation

struct Profession: Identifiable, Decodable, Equatable {
    let id: String
    let emoji: String
    let name: String
    let services: [String]
    let preselected: Int
}
