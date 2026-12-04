import Foundation

struct ClientPicker {
    static let maxOptions = 5

    var searchText = ""
    private(set) var selectedId: String?

    func options(from clients: [Client]) -> [BookClientOption] {
        let selected = clients.first { $0.id == selectedId }
        let matches = clients
            .filter { $0.id != selectedId }
            .bestMatches(for: searchText, limit: Self.maxOptions - (selected == nil ? 0 : 1))

        return ([selected].compactMap { $0 } + matches).map { client in
            BookClientOption(client: client, isSelected: client.id == selectedId)
        }
    }

    mutating func toggle(_ id: String) {
        if selectedId == id {
            selectedId = nil
        } else {
            select(id)
        }
    }

    mutating func select(_ id: String) {
        selectedId = id
        searchText = ""
    }
}
