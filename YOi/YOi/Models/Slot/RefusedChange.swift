struct RefusedChange: Equatable {
    enum Kind: Equatable {
        case delete
        case book
        case move(from: ShownWindow)
    }

    let date: String
    let time: String
    let kind: Kind
}
