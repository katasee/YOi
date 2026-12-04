enum SlotGuest: Equatable {
    case client(id: String)
    case note(String)

    var clientId: String? {
        guard case .client(let id) = self else { return nil }

        return id
    }

    var note: String? {
        guard case .note(let text) = self else { return nil }

        return text
    }
}
