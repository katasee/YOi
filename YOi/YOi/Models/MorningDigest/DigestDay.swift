struct DigestEntry: Equatable {
    enum Kind: Equatable {
        case booking(guest: String, service: String?)
        case plan(emoji: String, name: String)
    }

    let time: String
    let kind: Kind
}

struct DigestDay: Equatable {
    let date: String
    let entries: [DigestEntry]

    var bookingCount: Int {
        entries.count { entry in
            if case .booking = entry.kind { true } else { false }
        }
    }

    var planCount: Int {
        entries.count - bookingCount
    }
}
