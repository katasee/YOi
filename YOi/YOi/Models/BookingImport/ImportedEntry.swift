import Foundation

enum ImportSource: Codable, Equatable {
    case photo
    case text
    case manual
    case calendar(eventId: String)
}

enum ImportDoubt: String, Codable {
    case time
    case crossedOut
}

struct ImportedEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var date: String?
    var time: String?
    var name: String?
    var service: String?
    var price: Int?
    var source: ImportSource
    var doubts: Set<ImportDoubt> = []
    var timeChoices: [String] = []
    var isIncluded = true
}
