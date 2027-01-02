import Foundation

struct RepeatedName: Identifiable, Equatable {
    let id: String
    let name: String
    let count: Int
}

enum ImportQuestion: Identifiable, Equatable {
    case crossedOut(ImportedEntry)
    case missingDate(ImportedEntry)
    case missingTime(ImportedEntry)
    case missingName(ImportedEntry)
    case sameTime([ImportedEntry])
    case repeatedNames([RepeatedName])
    case tellApart([ImportedEntry])

    var id: String {
        switch self {
        case .crossedOut: "crossedOut \(entryKey)"
        case .missingDate: "missingDate \(entryKey)"
        case .missingTime: "missingTime \(entryKey)"
        case .missingName: "missingName \(entryKey)"
        case .sameTime: "sameTime \(entryKey)"
        case .repeatedNames(let names): "repeatedNames \(names.map(\.id).joined(separator: " "))"
        case .tellApart: "tellApart \(entryKey)"
        }
    }

    var entries: [ImportedEntry] {
        switch self {
        case .crossedOut(let entry), .missingDate(let entry), .missingTime(let entry), .missingName(let entry):
            [entry]
        case .sameTime(let entries), .tellApart(let entries):
            entries
        case .repeatedNames:
            []
        }
    }

    private var entryKey: String {
        entries.map(\.id.uuidString).joined(separator: " ")
    }
}
